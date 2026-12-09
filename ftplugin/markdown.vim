" Buffer-local setup for Markdown files
if exists('b:did_prose_markdown_ftplugin')
  finish
endif
let b:did_prose_markdown_ftplugin = 1

if get(g:, 'prose_markdown_fold_enabled', 1)
  call prose_markdown#setup_buffer()
endif
