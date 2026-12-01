#!/bin/bash
# test-tmux-status-wifi.sh: runs tmux-status-wifi against a fake iw that replays iw output for each kind of connection, and compares what the script prints. Run: tests/test-tmux-status-wifi.sh

root="$(dirname "$(readlink -f "$0")")/.."
script="${root}/install/usr/lib/wlanpi-shell-config/tmux-status-wifi"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
fail=0

cat >"${work}/iw" <<'EOF'
#!/bin/bash
dir="$(dirname "$0")"
case "$*" in
    dev) cat "${dir}/dev" 2>/dev/null ;;
    "dev "*" link") cat "${dir}/link-$2" 2>/dev/null || echo "Not connected." ;;
    "dev "*" info") cat "${dir}/info-$2" 2>/dev/null ;;
    "dev "*" scan dump") cat "${dir}/scan-$2" 2>/dev/null ;;
esac
EOF
chmod +x "${work}/iw"

expect() {
    local name="$1" want="$2" got
    got="$(PATH="${work}:${PATH}" "${script}")"
    if [ "${got}" = "${want}" ]; then
        echo "ok   ${name}"
    else
        echo "FAIL ${name}: want [${want}], got [${got}]"
        fail=1
    fi
    rm -f "${work}"/dev "${work}"/link-* "${work}"/info-* "${work}"/scan-*
}

monitor_then_station() {
    cat >"${work}/dev" <<'EOF'
phy#0
    Interface wlanpi0
        ifindex 8
        wdev 0x6
        addr 02:00:00:00:00:01
        type monitor
        channel 1 (2412 MHz), width: 20 MHz (no HT), center1: 2412 MHz
    Interface wlan0
        ifindex 3
        wdev 0x1
        addr 02:00:00:00:00:01
        type managed
        txpower 22.00 dBm
EOF
}

expect "no Wi-Fi interface" ""

BSSID=02:aa:aa:aa:aa:aa expect "no Wi-Fi interface, BSSID set in the environment" ""

monitor_then_station
expect "not connected" ""

monitor_then_station
cat >"${work}/link-wlan0" <<'EOF'
Connected to 02:11:22:33:44:c0 (on wlan0)
    SSID: example
    freq: 5500.0
    RX: 5165 bytes (24 packets)
    TX: 994 bytes (9 packets)
    signal: -51 dBm
    rx bitrate: 24.0 MBit/s
    tx bitrate: 13.0 MBit/s VHT-MCS 0 VHT-NSS 2
EOF
cat >"${work}/info-wlan0" <<'EOF'
Interface wlan0
    ifindex 9
    wdev 0x4
    addr 02:00:00:00:00:01
    ssid example
    type managed
    wiphy 0
    channel 100 (5500 MHz), width: 20 MHz, center1: 5500 MHz
    txpower 18.00 dBm
EOF
expect "one BSS, no MLO" "0211223344c0 -51|5G:100@20 ◎ "

monitor_then_station
cat >"${work}/link-wlan0" <<'EOF'
Connected to 02:11:22:33:44:c0 (on wlan0)
    SSID: example
    freq: 5210.0
    signal: -51 dBm
EOF
cat >"${work}/info-wlan0" <<'EOF'
Interface wlan0
    type managed
    channel 42 (5210 MHz), width: 80+80 MHz, center1: 5210 MHz, center2: 5775 MHz
    txpower 18.00 dBm
EOF
expect "one BSS, 80+80 MHz" "0211223344c0 -51|5G:42@80 ◎ "

monitor_then_station
cat >"${work}/link-wlan0" <<'EOF'
Connected to 02:11:22:33:44:b0 (on wlan0)
    SSID: example
    Link 1 BSSID 02:11:22:33:44:c0
        freq: 5805.0
MLD 02:11:22:33:44:b0 stats:
    RX: 6047 bytes (31 packets)
    TX: 2005 bytes (16 packets)
    signal: -43 dBm
    rx bitrate: 24.0 MBit/s
    tx bitrate: 68.8 MBit/s EHT-MCS 3 EHT-NSS 2 EHT-GI 0
EOF
cat >"${work}/info-wlan0" <<'EOF'
Interface wlan0
    ifindex 3
    wdev 0x1
    addr 02:00:00:00:00:01
    ssid example
    type managed
    wiphy 0
    MLD with links:
     - link ID  1 link addr 02:00:00:00:01:01
       channel 161 (5805 MHz), width: 20 MHz, center1: 5805 MHz
       txpower 22.00 dBm
EOF
expect "MLO, one link" "0211223344c0 -43|5G:161@20 ◎ "

three_links_one_in_use() {
    monitor_then_station
    cat >"${work}/link-wlan0" <<'EOF'
Connected to 02:11:22:33:44:b0 (on wlan0)
    SSID: example
    Link 1 BSSID 02:11:22:33:44:c0
        freq: 5280.0
    Link 2 BSSID 02:11:22:33:44:a0
        freq: 2412.0
    Link 0 BSSID 02:11:22:33:44:b0
        freq: 5975.0
MLD 02:11:22:33:44:b0 stats:
    RX: 4096001 bytes (28613 packets)
    TX: 14175839 bytes (61286 packets)
    signal: 0 dBm
    tx bitrate: 344.1 MBit/s EHT-MCS 13 EHT-NSS 2 EHT-GI 0
EOF
    cat >"${work}/info-wlan0" <<'EOF'
Interface wlan0
    ifindex 3
    wdev 0x1
    addr 02:00:00:00:00:01
    ssid example
    type managed
    wiphy 0
    MLD with links:
     - link ID  0 link addr 02:00:00:00:01:00
     - link ID  1 link addr 02:00:00:00:01:01
       channel 56 (5280 MHz), width: 20 MHz, center1: 5280 MHz
       txpower 22.00 dBm
     - link ID  2 link addr 02:00:00:00:01:02
EOF
}

three_links_one_in_use
cat >"${work}/scan-wlan0" <<'EOF'
BSS 02:11:22:33:44:a0(on wlan0)
    freq: 2412.0
    signal: -49.00 dBm
    SSID: example
    BSS Load:
         * station count: 1
BSS 02:11:22:33:44:c0(on wlan0) -- associated
    freq: 5280.0
    signal: -57.00 dBm
    SSID: example
EOF
expect "MLO, three links, one in use, 0 dBm for the MLD" "0211223344c0 -57|5G:56@20 ◎ "

three_links_one_in_use
expect "MLO, 0 dBm for the MLD, link not in the scan results" "0211223344c0|5G:56@20 ◎ "

monitor_then_station
cat >"${work}/link-wlan0" <<'EOF'
Connected to 02:11:22:33:44:b0 (on wlan0)
    SSID: example
    Link 0 BSSID 02:11:22:33:44:b0
        freq: 5975.0
    Link 1 BSSID 02:11:22:33:44:c0
        freq: 5180.0
MLD 02:11:22:33:44:b0 stats:
    signal: -48 dBm
EOF
cat >"${work}/info-wlan0" <<'EOF'
Interface wlan0
    type managed
    MLD with links:
     - link ID  0 link addr 02:00:00:00:01:00
       channel 5 (5975 MHz), width: 160 MHz, center1: 6025 MHz
       txpower 22.00 dBm
     - link ID  1 link addr 02:00:00:00:01:01
       channel 36 (5180 MHz), width: 80 MHz, center1: 5210 MHz
       txpower 22.00 dBm
EOF
expect "MLO, two links in use" "0211223344b0 -48|6G:5@160,5G:36@80 ◎ "

exit "${fail}"
