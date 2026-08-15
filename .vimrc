" Add line numbers
set number
set relativenumber

" Remove any background colours
autocmd ColorScheme * highlight Normal ctermbg=NONE guibg=NONE
autocmd ColorScheme * highlight NonText ctermbg=NONE guibg=NONE
autocmd ColorScheme * highlight LineNr ctermbg=NONE guibg=NONE
autocmd ColorScheme * highlight SignColumn ctermbg=NONE guibg=NONE

" Set color scheme
colorscheme catppuccin_mocha

" Set indentation rules
set expandtab
set tabstop=2
set shiftwidth=2

" Key rebindings
imap jj <Esc>

" Disable wordwrap
set nowrap

" Terminal GUI colors
set termguicolors

