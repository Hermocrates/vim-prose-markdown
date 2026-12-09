" vim-prose-markdown - Structural folding and writing tools for long-form Markdown
" Maintainer: Jean-Philippe Ayanidès <jean.philippe.ayanides at gmail dot com>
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
