" Minimal, zero-plugin, cross-platform UTF-8 Vim configuration

set nocompatible
filetype plugin indent on
syntax enable

" Encoding and file formats
set encoding=utf-8
set fileencodings=ucs-bom,utf-8,gb18030,latin1
set fileformats=unix,dos,mac

" UI and navigation
set number
set cursorline
set ruler
set showcmd
set showmode
set showmatch
set laststatus=2
set wildmenu
set scrolloff=5
set splitbelow
set splitright
set list
set listchars=tab:»\ ,trail:·,nbsp:␣
if exists('+termguicolors') && !empty($COLORTERM)
  set termguicolors
endif

" Search
set incsearch
set hlsearch
set ignorecase
set smartcase

" Indentation defaults
set autoindent
set smartindent
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4

" Editing behavior
set backspace=indent,eol,start
set hidden
set autoread
set history=1000
set nobackup
set nowritebackup
set noswapfile
set noerrorbells
set visualbell
set t_vb=
if has('mouse')
  set mouse=a
endif

" Status line: path, flags, filetype, encoding, fileformat, cursor position
set statusline=%f\ %m%r%h%w%=%y\ [%{&fileencoding?&fileencoding:&encoding}][%{&fileformat}]\ %l:%c\ %p%%

" Clear search highlight with Esc Esc in normal mode
nnoremap <silent> <Esc><Esc> :nohlsearch<CR>

augroup lazydot_vimrc
  autocmd!
  " Restore last cursor position when reopening a file
  autocmd BufReadPost *
        \ if line("'\"") >= 1 && line("'\"") <= line("$") && &ft !~# 'commit' |
        \   execute "normal! g`\"" |
        \ endif

  " Language-specific indentation
  autocmd FileType yaml,json,toml,markdown,html,css,javascript,typescript,ruby
        \ setlocal tabstop=2 shiftwidth=2 softtabstop=2 expandtab
  autocmd FileType make,go
        \ setlocal tabstop=4 shiftwidth=4 softtabstop=4 noexpandtab
augroup END
