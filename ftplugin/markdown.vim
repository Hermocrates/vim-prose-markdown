" Buffer-local setup for Markdown files
if exists('b:did_prose_markdown_ftplugin')
  finish
endif
let b:did_prose_markdown_ftplugin = 1

if get(g:, 'prose_markdown_fold_enabled', 1)
  call prose_markdown#setup_buffer()
endif

if get(g:, 'prose_markdown_wrap_enabled', 1)
  call prose_markdown#wrap#setup_mappings()
endif

if get(g:, 'prose_markdown_math_enabled', 1)
  call prose_markdown#math_unicode#setup_buffer()
endif

if get(g:, 'prose_markdown_nav_enabled', 1)
  call prose_markdown#navigation#setup_buffer()
endif

if get(g:, 'prose_markdown_table_enabled', 1)
  call prose_markdown#table#setup_buffer()
endif

if get(g:, 'prose_markdown_heading_enabled', 1)
  call prose_markdown#heading#setup_buffer()
endif

if get(g:, 'prose_markdown_para_enabled', 1)
  call prose_markdown#paragraph#setup_buffer()
endif
