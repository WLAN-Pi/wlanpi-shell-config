# wlanpi-shell-config

Opinionated shell configuration for WLAN Pi devices.

## Overview

This package provides optimized vim, tmux, and bash configurations.

## Features

- **tmux changes**
  - 25,000 line scrollback buffer
  - Vi copy mode with clipboard integration
  - Vim-style navigation and resize mode
  - A description for every key in `Prefix+?`
  - Floating shell, scrollback in Vim, and file browser (tmux 3.8 or later)

- **vim changes**
  - Space as leader key
  - Advanced split/buffer/tab management
  - Persistent undo
  - Yanks reach your local clipboard over SSH (OSC 52)
  - Optimized for network config files

- **Bash changes**
  - 10,000 line history with timestamps
  - Custom aliases
  - Raspberry Pi specific aliases
  - System monitoring shortcuts
  - fzf key bindings and completion
  - Git branch in the prompt
  - `~/.local/bin` on `PATH`

## Installation

### From PackageCloud

```bash
sudo apt update
sudo apt install wlanpi-shell-config
```

### From .deb File

```bash
sudo apt install ./wlanpi-shell-config_1.0.0_all.deb
```

### On existing systems

Configurations are installed to `/etc/skel/` and automatically copied to `/home/wlanpi/` if they don't exist.

Existing user configurations are not overwritten.

To manually adopt new configurations:

```bash
cp /etc/skel/.vimrc ~/
cp /etc/skel/.tmux.conf ~/
cp /etc/skel/.bash_aliases ~/
mkdir -p ~/.bashrc.d
cp /etc/skel/.bashrc.d/wlanpi-shell ~/.bashrc.d/
```

## Quick reference

See `man wlanpi-shell` for additional documentation.

### Vim

- **Leader key:** Space
- `Space+w` - Save
- `Space+q` - Quit
- `Space+sv` - Split side by side
- `Space+sh` - Split top and bottom
- `Space+wh/j/k/l` - Navigate windows
- `y` - Yank. If your terminal supports OSC 52, the text also reaches the clipboard of the computer you connect from. A yank over 4 MB is not sent. To change the limit, set `g:osc52_max_bytes` in `~/.vimrc.local`.

The mouse is on. The wheel scrolls, and a drag selects text in Visual mode. To select with your terminal instead, hold Shift while you drag. Some terminals use a different key.

To add your own Vim settings, create `~/.vimrc.local`. `~/.vimrc` loads that file last. A package upgrade updates `~/.vimrc` only while your copy has no edits.

### Tmux

- **Prefix key:** Ctrl+b
- `Prefix+?` - List every key with its description
- `` Prefix+` `` - Floating shell: open, focus, or close (tmux 3.8 or later)
- `Prefix+V` - Scrollback in Vim, read-only (tmux 3.8 or later)
- `Prefix+F` - Floating file browser (tmux 3.8 or later)
- `Prefix+r` - Enter resize mode
- `Prefix+S` - Synchronize panes
- `Prefix+[` - Enter copy mode (vi keybindings)

**Status bar:** Shows the host name, the session, and the time. A terminal 120 columns or wider also shows the network interface and, when connected, Wi-Fi info: the BSSID, the signal, and the band, channel, and width. For an MLO connection, the BSSID and the signal belong to the first link in use, and the status bar lists the channel of every link in use. CPU and RAM usage appear while either is at 80% or more.

To add your own tmux settings, create `~/.tmux.local.conf`. `~/.tmux.conf` loads that file after its own settings. A package upgrade updates `~/.tmux.conf` only while your copy has no edits. For example, `set-environment -g TMUX_STATUS_LOAD_PCT 50` shows CPU and RAM usage from 50%.

### Bash

- `Ctrl+R` - Search the command history with fzf
- `Ctrl+T` - Insert a file path with fzf
- `Alt+C` - Change to a directory with fzf
- `**` then `Tab` - Complete a path with fzf

Inside a git repository, the prompt shows the branch.

`~/.local/bin` is on `PATH`. A command that `pip` or `pipx` installs for your user runs by name, without a new login.

### Bash Aliases

- `journal` - Follow system journal
- `running` - List running services
- `ports` - List open ports (ss)
- `temps` - Show Pi temperature and voltage

## Customization

### Change default editor

To use nano instead of vim, add to `~/.bashrc`:

```bash
export EDITOR=nano
export VISUAL=nano
```

### Override configurations

Keep your own settings in files that the package does not manage. A package upgrade then keeps updating the packaged files.

- Vim: `~/.vimrc.local`
- tmux: `~/.tmux.local.conf`
- Bash: a new file in `~/.bashrc.d/`. `~/.bashrc` sources every file in that directory.

If you edit a packaged file such as `~/.vimrc`, later upgrades skip your copy. The new version is in `/etc/skel/`.

## Dependencies

- **Required:** vim, tmux, bash-completion, fzf
- **Optional:** xclip (tmux copies to the X clipboard in a desktop session)

**Note:** The fzf key bindings (Ctrl+R, Ctrl+T, Alt+C) and `**` completion come from the installed fzf (`fzf --bash`). They do not depend on fzf's documentation files, which a small image can leave out.

## Files

- `/etc/skel/.vimrc`
- `/etc/skel/.tmux.conf`
- `/etc/skel/.bash_aliases`
- `/etc/skel/.bashrc.d/wlanpi-shell`
- `/usr/lib/wlanpi-shell-config/tmux-status-network` - Network interface status
- `/usr/lib/wlanpi-shell-config/tmux-status-wifi` - Wi-Fi connection status
- `/usr/lib/wlanpi-shell-config/tmux-status-system` - CPU and RAM usage

## Building from source

```bash
# Clone repository
git clone https://github.com/WLAN-Pi/wlanpi-shell-config.git
cd wlanpi-shell-config

# Build package
dpkg-buildpackage -us -uc -b

# Or use sbuild for clean builds
sbuild
```

## Troubleshooting

### Shell enhancements not loading in SSH sessions

**Symptom:** FZF keybindings (Ctrl-R), custom aliases, and other shell enhancements don't work when connecting via SSH.

**Cause:** Missing `~/.profile` file. SSH creates login shells, which source `~/.profile` (not `~/.bashrc` directly). Without `~/.profile`, your `~/.bashrc` and `~/.bashrc.d/` enhancements are never loaded.

**Fix:** Copy the standard `.profile` from `/etc/skel/`:

```bash
cp /etc/skel/.profile ~/
```

Then reconnect your SSH session or run: `source ~/.profile`

## Contributing

Please submit pull requests to the main branch.

## Support

- Documentation: `man wlanpi-shell`
- Issues: https://github.com/WLAN-Pi/wlanpi-shell-config/issues
