" vim-prose-markdown - Structural folding and writing tools for long-form Markdown
" Maintainer: Hermocrates <56252772+Hermocrates@users.noreply.github.com>
" License: MIT

if exists('g:loaded_prose_markdown')
  finish
endif
let g:loaded_prose_markdown = 1

" Default configuration options (can be overridden in user's vimrc)
if !exists('g:prose_markdown_fold_enabled')
  let g:prose_markdown_fold_enabled = 1
endif

if !exists('g:prose_markdown_fold_persist')
  let g:prose_markdown_fold_persist = 1
endif

if !exists('g:prose_markdown_fold_dir')
  let g:prose_markdown_fold_dir = '.view'
endif

" Fold hard-wrapped multi-line paragraphs of 2+ lines (default: 0)
if !exists('g:prose_markdown_fold_multiline_paragraphs')
  let g:prose_markdown_fold_multiline_paragraphs = 0
endif

" Language for fold labels ('fr' or 'en'; auto-detected from v:lang by default)
if !exists('g:prose_markdown_lang')
  let g:prose_markdown_lang = (v:lang =~? '^fr' ? 'fr' : 'en')
endif

augroup ProseMarkdownFolds
  autocmd!
  autocmd BufWinLeave *.md call prose_markdown#save_folds()
  autocmd BufWinEnter *.md call prose_markdown#restore_folds()
  autocmd FileChangedShellPost *.md call prose_markdown#restore_folds()
  autocmd TextChanged,InsertLeave,VimResized *.md call prose_markdown#refresh_folds()
augroup END

" Enable/disable predictive Unicode math mode setup in Markdown buffers
if !exists('g:prose_markdown_math_enabled')
  let g:prose_markdown_math_enabled = 1
endif

" Toggle keybindings for Unicode math mode (set to '' to disable)
if !exists('g:prose_markdown_math_toggle_key')
  let g:prose_markdown_math_toggle_key = '<Leader>m'
endif

if !exists('g:prose_markdown_math_toggle_ikey')
  let g:prose_markdown_math_toggle_ikey = '<C-g>m'
endif

" Custom symbol additions, overrides, or removals (empty string disables a trigger)
if !exists('g:prose_markdown_math_symbols')
  let g:prose_markdown_math_symbols = {}
endif

" Enable/disable visual-line prose navigation in Markdown buffers
if !exists('g:prose_markdown_nav_enabled')
  let g:prose_markdown_nav_enabled = 1
endif

" Set buffer-local wrap display options (wrap, linebreak, nolist, display+=lastline)
if !exists('g:prose_markdown_nav_wrap_options')
  let g:prose_markdown_nav_wrap_options = 1
endif
