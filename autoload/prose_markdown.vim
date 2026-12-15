" Autoloaded functions for vim-prose-markdown

" Initialize buffer-local folding settings and commands
function! prose_markdown#setup_buffer() abort
  call prose_markdown#compute_folds()
  setlocal foldmethod=expr
  setlocal foldexpr=prose_markdown#get_fold_level(v:lnum)
  setlocal foldlevel=0
  setlocal foldclose=
  setlocal foldenable
  setlocal foldtext=prose_markdown#fold_text()

  " Manual command to recompute and realign all folds immediately
  command! -buffer MdFoldRefresh call prose_markdown#refresh_folds()
endfunction

" Return precomputed fold level for a given line number
function! prose_markdown#get_fold_level(lnum) abort
  if !exists('b:prose_md_fold_levels') || a:lnum > len(b:prose_md_fold_levels)
    return 0
  endif
  return b:prose_md_fold_levels[a:lnum - 1]
endfunction

" Return 1 if a line is a plain prose paragraph line (not blank, code, heading, list, quote, table, or rule)
function! s:is_paragraph_line(line, list_re, quote_re) abort
  if a:line =~# '^\s*$'
        \ || a:line =~# '^\s*\(```\|\~\~\~\)'
        \ || a:line =~# '^#\+\s'
        \ || a:line =~# a:list_re
        \ || a:line =~# a:quote_re
        \ || a:line =~# '^\s*|'
        \ || a:line =~# '^\s*\%(\%(\*\s*\)\{3,}\|\%(-\s*\)\{3,}\|\%(_\s*\)\{3,}\|=\+\)\s*$'
    return 0
  endif
  return 1
endfunction

" Single-pass O(N) fold level computation for headings, code blocks, nested lists, blockquotes, tables, and paragraphs
function! prose_markdown#compute_folds() abort
  if &filetype !=# 'markdown'
    return
  endif

  let l:total = line('$')
  let l:lines = getline(1, l:total)
  let l:levels = repeat(['='], l:total)
  let l:starts = repeat([0], l:total)
  let l:in_code = 0
  let l:gutter = (&number || &relativenumber ? max([&numberwidth, len(string(l:total)) + 1]) : 0) + &foldcolumn
  let l:max_width = winwidth(0) - l:gutter - 2
  let l:list_re = '^\s*\([*+-]\|\d\+[.)]\)\s'
  let l:quote_re = '^\s*>'
  let l:table_re = '^\s*|'
  let l:fold_multiline = get(g:, 'prose_markdown_fold_multiline_paragraphs', 0)
  let l:list_stack = []

  let l:i = 0
  while l:i < l:total
    let l:line = l:lines[l:i]
    let l:next = (l:i + 1 < l:total) ? l:lines[l:i + 1] : ''

    " 1. Fenced code blocks (``` or ~~~)
    if l:line =~# '^\s*\(```\|\~\~\~\)'
      if !l:in_code
        let l:in_code = 1
        let l:levels[l:i] = 'a1'
        let l:starts[l:i] = 1
      else
        let l:in_code = 0
        let l:levels[l:i] = 's1'
      endif
      let l:i += 1
      continue
    endif

    if l:in_code
      let l:levels[l:i] = '='
      let l:i += 1
      continue
    endif

    " 2. Markdown headings (#, ##, ###...)
    if l:line =~# '^#\+\s'
      let l:list_stack = []
      let l:header_lvl = len(matchstr(l:line, '^#\+'))
      let l:levels[l:i] = '>' . l:header_lvl
      let l:starts[l:i] = 1
      let l:i += 1
      continue
    endif

    " 3. Nested lists: fold only sub-lists (indentation > parent item)
    if l:line =~# l:list_re
      let l:curr_indent = indent(l:i + 1)
      let l:next_is_list = (l:next =~# l:list_re)
      let l:next_indent = l:next_is_list ? indent(l:i + 2) : -1

      " Current item has a deeper child item right after it -> open fold
      if l:next_is_list && l:next_indent > l:curr_indent
        let l:levels[l:i] = 'a1'
        let l:starts[l:i] = 1
        call add(l:list_stack, l:curr_indent)
      " Inside a sub-list and next line unindents or exits the list -> close fold(s)
      elseif !empty(l:list_stack) && (!l:next_is_list || l:next_indent < l:curr_indent)
        let l:drop = 0
        while !empty(l:list_stack) && (!l:next_is_list || l:list_stack[-1] >= l:next_indent)
          call remove(l:list_stack, -1)
          let l:drop += 1
        endwhile
        let l:levels[l:i] = l:drop > 0 ? 's' . l:drop : '='
      else
        let l:levels[l:i] = '='
      endif
      let l:i += 1
      continue
    endif

    let l:list_stack = []

    " 4. Blockquotes (>): fold blocks of 2+ lines, including the 1st trailing blank line if present
    if l:line =~# l:quote_re
      let l:j = l:i
      while l:j + 1 < l:total && l:lines[l:j + 1] =~# l:quote_re
        let l:j += 1
      endwhile
      if l:j > l:i
        let l:levels[l:i] = 'a1'
        let l:starts[l:i] = 1
        if l:j + 1 < l:total && l:lines[l:j + 1] =~# '^\s*$'
          let l:levels[l:j + 1] = 's1'
          let l:i = l:j + 2
        else
          let l:levels[l:j] = 's1'
          let l:i = l:j + 1
        endif
        continue
      endif
    endif

    " 5. Pipe tables (| ... |): fold blocks of 2+ lines, including the 1st trailing blank line if present
    if l:line =~# l:table_re
      let l:j = l:i
      while l:j + 1 < l:total && l:lines[l:j + 1] =~# l:table_re
        let l:j += 1
      endwhile
      if l:j > l:i
        let l:levels[l:i] = 'a1'
        let l:starts[l:i] = 1
        if l:j + 1 < l:total && l:lines[l:j + 1] =~# '^\s*$'
          let l:levels[l:j + 1] = 's1'
          let l:i = l:j + 2
        else
          let l:levels[l:j] = 's1'
          let l:i = l:j + 1
        endif
        continue
      endif
    endif

    " 6. Hard-wrapped multi-line paragraphs (opt-in, 2+ consecutive prose lines + optional 1st blank line)
    if l:fold_multiline && s:is_paragraph_line(l:line, l:list_re, l:quote_re)
      let l:j = l:i
      while l:j + 1 < l:total && s:is_paragraph_line(l:lines[l:j + 1], l:list_re, l:quote_re)
        let l:j += 1
      endwhile
      if l:j > l:i
        let l:levels[l:i] = 'a1'
        let l:starts[l:i] = 1
        if l:j + 1 < l:total && l:lines[l:j + 1] =~# '^\s*$'
          let l:levels[l:j + 1] = 's1'
          let l:i = l:j + 2
        else
          let l:levels[l:j] = 's1'
          let l:i = l:j + 1
        endif
        continue
      endif
    endif

    " 7. Long single-line paragraphs (> 1 visual line) followed by a blank line
    if l:line !~# '^\s*$' && strdisplaywidth(l:line) > l:max_width && l:next =~# '^\s*$'
      let l:levels[l:i] = 'a1'
      let l:starts[l:i] = 1
      if l:i + 1 < l:total
        let l:levels[l:i + 1] = 's1'
        let l:i += 2
        continue
      endif
    endif

    let l:levels[l:i] = '='
    let l:i += 1
  endwhile

  let b:prose_md_fold_levels = l:levels
  let b:prose_md_fold_starts = l:starts
endfunction

" Recompute fold tree while preserving currently open folds in the buffer
function! prose_markdown#refresh_folds() abort
  if &filetype !=# 'markdown' || !exists('b:prose_md_fold_starts')
    return
  endif

  let l:view = winsaveview()
  let l:total = line('$')

  " Snapshot unfolded lines before recomputing fold levels so line-count
  " shifts (e.g. paragraph join/split or multi-line edits) never desync
  " against the stale b:prose_md_fold_starts array.
  let l:was_open = []
  for l:lnum in range(1, l:total)
    call add(l:was_open, foldclosed(l:lnum) == -1)
  endfor

  call prose_markdown#compute_folds()

  let l:currently_open = []
  for l:lnum in range(1, l:total)
    if get(b:prose_md_fold_starts, l:lnum - 1, 0) && l:was_open[l:lnum - 1]
      call add(l:currently_open, s:get_line_signature(l:lnum))
    endif
  endfor

  setlocal foldmethod=expr
  normal! zM

  for l:lnum in range(1, l:total)
    if get(b:prose_md_fold_starts, l:lnum - 1, 0) && foldclosed(l:lnum) != -1
      if index(l:currently_open, s:get_line_signature(l:lnum)) >= 0
        silent! execute l:lnum . 'foldopen'
      endif
    endif
  endfor

  call winrestview(l:view)
endfunction

" Build path to the local .folds state file
function! s:get_fold_state_file() abort
  let l:subdir = get(g:, 'prose_markdown_fold_dir', '.view')
  let l:dir = fnamemodify(expand('%:p:h') . '/' . l:subdir, ':p')
  if !isdirectory(l:dir)
    call mkdir(l:dir, 'p')
  endif
  return l:dir . expand('%:t') . '.folds'
endfunction

" Generate resilient text signature using g:prose_markdown_fold_sig_words
" (0 = exact full-line match; N > 0 = first N words for non-heading fold starts)
function! s:get_line_signature(lnum) abort
  let l:line = getline(a:lnum)
  let l:sig_words = get(g:, 'prose_markdown_fold_sig_words', 5)
  if l:line =~# '^\s*\(```\|\~\~\~\)' || l:line =~# '^\s*>\s*$'
    let l:next_line = getline(a:lnum + 1)
    if l:sig_words <= 0
      return l:line . ' | ' . l:next_line
    endif
    return l:line . ' | ' . strcharpart(l:next_line, 0, 30)
  endif
  if l:line =~# '^#\+\s' || l:sig_words <= 0
    return l:line
  endif
  let l:words = split(l:line, '\s\+')
  return join(l:words[0 : l:sig_words - 1], ' ')
endfunction

" Persist signatures of currently open fold headers to disk
" Skips unsaved modified buffers (e.g. :q!) and buffers not yet written to disk
function! prose_markdown#save_folds() abort
  if &filetype !=# 'markdown'
        \ || !get(g:, 'prose_markdown_fold_persist', 1)
        \ || !exists('b:prose_md_fold_starts')
        \ || &modified
        \ || empty(expand('%'))
        \ || !filereadable(expand('%:p'))
    return
  endif

  let l:open_sigs = []
  for l:lnum in range(1, line('$'))
    if get(b:prose_md_fold_starts, l:lnum - 1, 0) && foldclosed(l:lnum) == -1
      let l:sig = s:get_line_signature(l:lnum)
      if !empty(l:sig) && index(l:open_sigs, l:sig) < 0
        call add(l:open_sigs, l:sig)
      endif
    endif
  endfor

  call writefile(l:open_sigs, s:get_fold_state_file())
endfunction

" Restore open folds from text signatures (resilient to external line shifts)
function! prose_markdown#restore_folds() abort
  if &filetype !=# 'markdown' || !get(g:, 'prose_markdown_fold_enabled', 1)
    return
  endif

  call prose_markdown#compute_folds()
  if !get(g:, 'prose_markdown_fold_persist', 1)
    return
  endif

  let l:state_file = s:get_fold_state_file()
  if !filereadable(l:state_file)
    return
  endif

  normal! zM
  let l:open_sigs = readfile(l:state_file)

  for l:lnum in range(1, line('$'))
    if get(b:prose_md_fold_starts, l:lnum - 1, 0) && foldclosed(l:lnum) != -1
      let l:sig = s:get_line_signature(l:lnum)
      if index(l:open_sigs, l:sig) >= 0
        silent! execute l:lnum . 'foldopen'
      endif
    endif
  endfor

  normal! gg
endfunction

" Format localized line count and nesting level badge
function! s:format_fold_info(lines, level) abort
  let l:lang = get(g:, 'prose_markdown_lang', 'en')

  if l:lang ==# 'fr'
    let l:l_str = a:lines . (a:lines > 1 ? ' lignes' : ' ligne')
    let l:lvl_str = (a:level == 1 ? '1er' : a:level . 'e') . ' niveau'
    return ' [' . l:l_str . ', ' . l:lvl_str . ']'
  else
    let l:l_str = a:lines . (a:lines > 1 ? ' lines' : ' line')
    let l:suffix = (a:level % 100 >= 11 && a:level % 100 <= 13) ? 'th'
          \ : (a:level % 10 == 1 ? 'st' : (a:level % 10 == 2 ? 'nd' : (a:level % 10 == 3 ? 'rd' : 'th')))
    return ' [' . l:l_str . ', ' . a:level . l:suffix . ' level]'
  endif
endfunction

" Custom foldtext: left-aligned first line, dash fill, right-aligned metadata badge
function! prose_markdown#fold_text() abort
  let l:line = getline(v:foldstart)
  let l:line_count = v:foldend - v:foldstart + 1
  let l:info = s:format_fold_info(l:line_count, v:foldlevel)

  let l:gutter = (&number || &relativenumber ? max([&numberwidth, len(string(line('$'))) + 1]) : 0) + &foldcolumn
  let l:win_width = winwidth(0) - l:gutter

  let l:info_width = strdisplaywidth(l:info)
  let l:max_text_width = l:win_width - l:info_width - 5

  if strdisplaywidth(l:line) > l:max_text_width
    let l:line = strcharpart(l:line, 0, max([5, l:max_text_width - 1])) . '…'
  endif

  let l:text_width = strdisplaywidth(l:line)
  let l:dashes_count = max([2, l:win_width - l:text_width - l:info_width - 1])

  return l:line . ' ' . repeat('-', l:dashes_count) . l:info
endfunction
