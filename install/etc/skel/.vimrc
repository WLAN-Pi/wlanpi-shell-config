" Vim skips defaults.vim when a user vimrc exists, so source it here.
unlet! skip_defaults_vim
source $VIMRUNTIME/defaults.vim

" Vim's default mouse protocol in tmux shows no drag selection and stops at column 223.
if &term =~# '^tmux'
    set ttymouse=sgr
endif

" A mapping keeps the leader it was defined with, so set it before any mapping.
let mapleader = " "

" Basic settings
set encoding=utf-8                 " Use UTF-8 encoding
set fileencoding=utf-8             " Use UTF-8 encoding for written files

" UI configuration
colorscheme industry               " Theme
set number                         " Show line numbers
set relativenumber                 " Show relative line numbers
set showmatch                      " Highlight matching brackets
set laststatus=2                   " Always show status line
set noerrorbells                   " No sounds on errors
set visualbell                     " Flash screen instead of beeping

" Status line
highlight StatusLine ctermbg=234 ctermfg=250 guibg=#1c1c1c guifg=#bcbcbc
highlight StatusLineNC ctermbg=235 ctermfg=242 guibg=#262626 guifg=#6c6c6c
set statusline=
set statusline+=%{$USER=='root'?'[ROOT]\ ':''}
set statusline+=%f                " filename
set statusline+=%m                " modified flag
set statusline+=%=%y\ %l:%c\ %p%%

" Cursor visibility
set cursorline                     " Highlight current line
"set nocursorline                   " Do not highlight current line
highlight CursorLine cterm=bold ctermbg=234 guibg=Grey15
highlight Cursor ctermfg=Black ctermbg=Green

" Default indentation settings
set expandtab
set tabstop=4
set softtabstop=4
set shiftwidth=4
set autoindent
set smartindent

augroup indentation_settings
    autocmd!
    " Webdev
    autocmd FileType html,css,javascript,typescript,json,yaml,yml setlocal expandtab tabstop=2 softtabstop=2 shiftwidth=2

    " Debian
    autocmd BufRead,BufNewFile **/debian/control,**/debian/rules,**/debian/changelog setlocal noexpandtab tabstop=8 softtabstop=8 shiftwidth=8

    " Make
    autocmd FileType make setlocal noexpandtab tabstop=8 shiftwidth=8
    autocmd BufRead,BufNewFile Makefile,makefile setlocal noexpandtab tabstop=8 shiftwidth=8

    " Docs and logs
    autocmd FileType markdown,text,log setlocal expandtab tabstop=2 softtabstop=2 shiftwidth=2
augroup END

augroup spell_check
    autocmd!
    autocmd FileType markdown,text,gitcommit setlocal spell spelllang=en_us
augroup END

" Search
set hlsearch                       " Highlight matches
set ignorecase                     " Ignore case when searching
set smartcase                      " Override 'ignorecase' if search contains uppercase

" File handling
set confirm                        " Prompt to save changes
set autoread                       " Automatically read file changes from outside
augroup external_changes
    autocmd!
    autocmd FocusGained * checktime
augroup END
set hidden                         " Allow buffer switching without saving
set nobackup                       " Don't create backup files
set noswapfile                     " Don't create swap files
set undofile                       " Persistent undo
set undodir=~/.vim/undodir         " Where to save undo histories
set history=1000                   " Command history

" Sending blocks Vim: about 0.6 s for 4 MB and over 1 s for 8 MB on a CM4.
function! s:Osc52Yank() abort
    if v:event.operator !=# 'y'
        return
    endif
    let linewise = v:event.regtype ==# 'V'
    " join() sizes a large yank several times faster than str2blob() does.
    if strlen(join(v:event.regcontents, "\n")) + linewise <= get(g:, 'osc52_max_bytes', 4000000)
        call echoraw("\e]52;c;" .. base64_encode(str2blob(v:event.regcontents + (linewise ? [''] : []))) .. "\x07")
    endif
endfunction

" Inside tmux, OSC 52 needs set-clipboard on. As in tmux, only xterm-like terminals get it.
if &term =~# '^\(xterm\|tmux\)'
    augroup osc52_yank
        autocmd!
        autocmd TextYankPost * call s:Osc52Yank()
    augroup END
endif

" Navigation and editing
nnoremap <leader>zz :let &scrolloff=999-&scrolloff<CR>
set scrolloff=999                  " Keep center except when at beginning or end of the file
set whichwrap+=<,>,h,l             " Allow specified keys to move to the previous/next line

" Performance
set lazyredraw                     " Don't redraw during macros

" Key mappings
" A comment after a mapping becomes part of the mapping, so comments sit above.
nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <leader>h :nohlsearch<CR>

" Window splits
nnoremap <leader>sv :vsplit<CR>
nnoremap <leader>sh :split<CR>

" More natural split opening
set splitbelow                     " Open new horizontal splits below
set splitright                     " Open new vertical splits to the right

" Window navigation (using window prefix)
nnoremap <leader>wh <C-w>h
nnoremap <leader>wj <C-w>j
nnoremap <leader>wk <C-w>k
nnoremap <leader>wl <C-w>l

" Window resizing
nnoremap <leader>= <C-w>=
nnoremap <leader>+ <C-w>5+
nnoremap <leader>- <C-w>5-
nnoremap <leader>> <C-w>5>
nnoremap <leader>< <C-w>5<

" Window management
nnoremap <leader>o <C-w>o

" Buffer navigation
nnoremap <leader>bn :bnext<CR>
nnoremap <leader>bp :bprev<CR>
nnoremap <leader>bd :bdelete<CR>

" Session management
set sessionoptions=blank,buffers,curdir,folds,help,tabpages,winsize
nnoremap <leader>ss :mksession! ~/.vim/session.vim<CR>
nnoremap <leader>rs :source ~/.vim/session.vim<CR>

" Enhanced auto-completion
set complete+=kspell
set completeopt=menuone,longest
inoremap <expr> <Tab> pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"

" Enhanced jump navigation
nnoremap <leader>j :jumps<CR>
nnoremap <C-o> <C-o>zz
nnoremap <C-i> <C-i>zz

" Track and navigate recently used files
nnoremap <leader>fr :browse oldfiles<CR>

" File explorer improvements
let g:netrw_banner = 0            " Hide banner
let g:netrw_liststyle = 3         " Tree view
let g:netrw_browse_split = 4      " Open in previous window
let g:netrw_winsize = 25          " Width of explorer
nnoremap <leader>fe :Lexplore<CR>

" Tab navigation
nnoremap <leader>tn :tabnew<CR>
nnoremap <leader>tc :tabclose<CR>
nnoremap <leader>to :tabonly<CR>
nnoremap <C-h> :tabprevious<CR>
nnoremap <C-l> :tabnext<CR>

" Folding
set foldmethod=indent              " Fold based on indentation
set foldnestmax=10                 " Maximum fold nesting level
set nofoldenable                   " Don't fold by default
if !isdirectory($HOME."/.vim")
    call mkdir($HOME."/.vim", "p", 0700)
endif

if !isdirectory($HOME."/.vim/undodir")
    call mkdir($HOME."/.vim/undodir", "p", 0700)
endif

" Enable persistent registers between vim sessions
set viminfo='100,<1000,s10,h,\"1000,n~/.vim/viminfo

" Your own settings: the package stops updating this file once you edit it.
if filereadable(expand('~/.vimrc.local'))
    source ~/.vimrc.local
endif
