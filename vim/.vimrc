" Basic sensible vimrc
syntax enable
filetype plugin indent on

set number
set ruler
set hidden
set cursorline
set autoindent
set smartindent
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4
set backspace=indent,eol,start
set incsearch
set hlsearch
set ignorecase
set smartcase
set updatetime=300
set scrolloff=999

" Keep cursor centered during scrolling and searching
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
nnoremap n nzzzv
nnoremap N Nzzzv

" Rust specific settings
autocmd FileType rust setlocal textwidth=100 colorcolumn=100
autocmd FileType rust setlocal formatoptions+=c formatoptions+=r formatoptions+=o
