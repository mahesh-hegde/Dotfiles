" SENsible.vim - Defaults everyone can agree on
" Maintainer:   Tim Pope <http://tpo.pe/>
" VerSION:      1.1

if &compatible
  finish
else
  let g:loaded_sensible = 1
endif

if has("autocmd")
  filetype plugin indent on
endif
if has("syntax") && !exists('g:syntax_on')
  syntax enable
endif

" Use :help 'option' to see the documentation for the given option.

set autoindent
set backspace=indent,eol,start
set complete-=i
set smarttab

set nrformats-=octal

set ttimeout
set ttimeoutlen=100

set incsearch

set laststatus=2
set ruler
set showcmd
set wildmenu

set display+=lastline
set encoding=utf-8

set number
set tabstop=4
set shiftwidth=4
set mouse=nvi
set statusline+=%#warningmsg#
set statusline+=%*

filetype plugin on

set autowrite
set autoindent
set completeopt+=longest

set laststatus=2
" Save cursor position while switching files
set hidden

"" Move to last or next line from ends, using left-right keys
"" (like in normal text editor).
set whichwrap=b,s,<,>,[,]

colorscheme zellner
:autocmd InsertEnter * set cursorline
:autocmd InsertLeave * set nocursorline
:inoremap jk 

" Copy to and paste from MacOS clipboard
set clipboard=unnamed

set tabstop=4 shiftwidth=4 expandtab

:lua require('lsp_config')

