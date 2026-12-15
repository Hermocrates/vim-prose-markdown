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

" Number of leading words used to match fold start lines when persisting/refreshing
" folds (default: 5; set to 0 to require an exact full-line match)
if !exists('g:prose_markdown_fold_sig_words')
  let g:prose_markdown_fold_sig_words = 5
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
  autocmd BufWritePost,BufWinLeave *.md call prose_markdown#save_folds()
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

" Enable/disable Markdown pipe table alignment, compaction, and visual truncation
if !exists('g:prose_markdown_table_enabled')
  let g:prose_markdown_table_enabled = 1
endif

" Normal-mode toggle keybinding for Markdown tables (set to '' to disable)
if !exists('g:prose_markdown_table_toggle_key')
  let g:prose_markdown_table_toggle_key = '<Leader>t'
endif

" Normal-mode toggle keybinding for full-cell preview popup inside tables (set to '' to disable)
if !exists('g:prose_markdown_table_cell_key')
  let g:prose_markdown_table_cell_key = '<Leader>c'
endif

" Normal-mode next/previous cell navigation inside tables (set to '' to disable;
" preserves existing user vimrc mappings outside tables)
if !exists('g:prose_markdown_table_next_cell_key')
  let g:prose_markdown_table_next_cell_key = '<Tab>'
endif

if !exists('g:prose_markdown_table_prev_cell_key')
  let g:prose_markdown_table_prev_cell_key = '<S-Tab>'
endif

" Compact table style: 0 = ultra-compact ('|a|b|'), 1 = spaced ('| a | b |')
if !exists('g:prose_markdown_table_compact_spaces')
  let g:prose_markdown_table_compact_spaces = 0
endif

" Maximum displayed table width when aligned: 0 = auto window width, >0 = explicit columns, -1 = unlimited
if !exists('g:prose_markdown_table_max_width')
  let g:prose_markdown_table_max_width = 0
endif

" Visual truncation indicator characters for overflowing aligned table cells
if !exists('g:prose_markdown_table_truncate_right_char')
  let g:prose_markdown_table_truncate_right_char = '▸'
endif

if !exists('g:prose_markdown_table_truncate_left_char')
  let g:prose_markdown_table_truncate_left_char = '◂'
endif

" Temporarily switch to 'nowrap' while cursor is inside an unfolded wide aligned table
" so Vim's Conceal renders each row on a single line (default: 1)
if !exists('g:prose_markdown_table_auto_nowrap')
  let g:prose_markdown_table_auto_nowrap = 1
endif

" Enable/disable lightweight O(n) syntax highlighting for Markdown pipe tables (default: 0)
if !exists('g:prose_markdown_table_syntax_enabled')
  let g:prose_markdown_table_syntax_enabled = 0
endif

" Enable/disable Markdown heading level keybindings in Markdown buffers
if !exists('g:prose_markdown_heading_enabled')
  let g:prose_markdown_heading_enabled = 1
endif

" Normal/Visual-mode keybindings to increase/decrease heading depth ('#' count; '' to disable)
if !exists('g:prose_markdown_heading_inc_key')
  let g:prose_markdown_heading_inc_key = '<Leader>h'
endif

if !exists('g:prose_markdown_heading_dec_key')
  let g:prose_markdown_heading_dec_key = '<Leader>H'
endif

" Insert-mode keybindings to increase/decrease heading depth ('' to disable)
if !exists('g:prose_markdown_heading_inc_ikey')
  let g:prose_markdown_heading_inc_ikey = '<C-g>h'
endif

if !exists('g:prose_markdown_heading_dec_ikey')
  let g:prose_markdown_heading_dec_ikey = '<C-g>H'
endif

" Enable/disable transient repeatable submode after <Leader>h / <Leader>H (default: 1)
if !exists('g:prose_markdown_heading_repeat')
  let g:prose_markdown_heading_repeat = 1
endif

" Enable/disable Markdown paragraph single-line / multi-line toggle
if !exists('g:prose_markdown_para_enabled')
  let g:prose_markdown_para_enabled = 1
endif

" Normal/Visual-mode keybinding to toggle paragraph wrapping ('' to disable)
if !exists('g:prose_markdown_para_toggle_key')
  let g:prose_markdown_para_toggle_key = '<Leader>p'
endif

" Target wrap width for splitting paragraphs: 0 = buffer 'textwidth' (or 80 if 0), >0 = explicit columns
if !exists('g:prose_markdown_para_width')
  let g:prose_markdown_para_width = 0
endif
