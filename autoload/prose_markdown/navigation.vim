" vim-prose-markdown - Visual-line prose navigation for Markdown buffers
" Location: autoload/prose_markdown/navigation.vim
" License: MIT

" Initialize buffer-local visual-line navigation mappings and wrap display options
function! prose_markdown#navigation#setup_buffer() abort
  if get(g:, 'prose_markdown_nav_wrap_options', 1)
    setlocal wrap linebreak nolist
    setlocal display+=lastline
  endif

  " Visual-line navigation (Normal mode)
  nnoremap <buffer> <silent> <Up>   gk
  nnoremap <buffer> <silent> <Down> gj
  nnoremap <buffer> <silent> <Home> g0
  nnoremap <buffer> <silent> <End>  g$

  " Real-line navigation via Meta/Alt (Normal mode)
  nnoremap <buffer> <silent> <M-Up>   k
  nnoremap <buffer> <silent> <M-Down> j
  nnoremap <buffer> <silent> <M-Home> 0
  nnoremap <buffer> <silent> <M-End>  $

  " Visual-line navigation (Visual mode)
  xnoremap <buffer> <silent> <Up>   gk
  xnoremap <buffer> <silent> <Down> gj
  xnoremap <buffer> <silent> <Home> g0
  xnoremap <buffer> <silent> <End>  g$

  " Real-line navigation via Meta/Alt (Visual mode)
  xnoremap <buffer> <silent> <M-Up>   k
  xnoremap <buffer> <silent> <M-Down> j
  xnoremap <buffer> <silent> <M-Home> 0
  xnoremap <buffer> <silent> <M-End>  $

  " Visual-line navigation (Insert mode; preserve completion popup navigation)
  inoremap <buffer> <silent> <expr> <Up>   pumvisible() ? "\<Up>" : "\<C-o>gk"
  inoremap <buffer> <silent> <expr> <Down> pumvisible() ? "\<Down>" : "\<C-o>gj"
  inoremap <buffer> <silent> <Home> <C-o>g0
  inoremap <buffer> <silent> <End>  <C-o>g$

  " Real-line navigation via Meta/Alt (Insert mode)
  inoremap <buffer> <silent> <M-Up>   <C-o>k
  inoremap <buffer> <silent> <M-Down> <C-o>j
  inoremap <buffer> <silent> <M-Home> <C-o>0
  inoremap <buffer> <silent> <M-End>  <C-o>$
endfunction
