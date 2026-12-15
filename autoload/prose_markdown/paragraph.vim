" vim-prose-markdown - Markdown-aware paragraph split (hard-wrap) and join
" Location: autoload/prose_markdown/paragraph.vim
" License: MIT

let s:list_re = '^\(\s*\%([*+-]\|\d\+[.)]\)\s\+\%(\[[ xX]\]\s\+\)\?\)\(.*\)$'
let s:rule_re = '^\s*\%(\%(\*\s*\)\{3,}\|\%(-\s*\)\{3,}\|\%(_\s*\)\{3,}\|=\+\)\s*$'

" Return a 0-indexed list marking lines up to a:max_lnum that are inside or
" delimit a fenced code block (``` or ~~~).
function! s:fenced_lines(max_lnum) abort
  let l:fenced = repeat([0], a:max_lnum)
  let l:in_fence = 0
  let l:fence_char = ''
  let l:fence_len = 0

  for l:lnum in range(1, a:max_lnum)
    let l:line = getline(l:lnum)
    if !l:in_fence
      let l:m = matchlist(l:line, '^\s*\(`\{3,}\|\~\{3,}\)')
      if !empty(l:m)
        let l:in_fence = 1
        let l:fence_char = l:m[1][0]
        let l:fence_len = len(l:m[1])
        let l:fenced[l:lnum - 1] = 1
      endif
    else
      let l:fenced[l:lnum - 1] = 1
      let l:close_re = '^\s*' . escape(l:fence_char, '~') . '\{' . l:fence_len . ',}\s*$'
      if l:line =~# l:close_re
        let l:in_fence = 0
      endif
    endif
  endfor

  return l:fenced
endfunction

" Return 1 if a line is a non-prose structural boundary (blank, heading, table, rule)
function! s:is_boundary_text(text) abort
  return a:text =~# '^\s*$'
        \ || a:text =~# '^#\+\(\s\|$\)'
        \ || a:text =~# '^\s*|'
        \ || a:text =~# s:rule_re
endfunction

" Classify a line (already verified not fenced):
" Returns dict: {'kind': 'skip'|'quote'|'list'|'plain', ...}
function! s:classify_line(line) abort
  if s:is_boundary_text(a:line)
    return {'kind': 'skip'}
  endif

  " Blockquote line: > ...
  let l:qm = matchlist(a:line, '^\(\s*\%(>\s*\)\+\)\(.*\)$')
  if !empty(l:qm)
    let l:inner = l:qm[2]
    if s:is_boundary_text(l:inner) || l:inner =~# s:list_re
      return {'kind': 'skip'}
    endif
    let l:depth = len(substitute(l:qm[1], '[^>]', '', 'g'))
    let l:pre = l:qm[1]
    if l:pre !~# '\s$'
      let l:pre .= ' '
    endif
    return {
          \ 'kind': 'quote',
          \ 'depth': l:depth,
          \ 'prefix': l:pre,
          \ 'raw_pre_len': len(l:qm[1]),
          \ 'body': l:inner,
          \ }
  endif

  " List item line: - / * / + / 1. / 1) (with optional task checkbox)
  let l:lm = matchlist(a:line, s:list_re)
  if !empty(l:lm)
    return {
          \ 'kind': 'list',
          \ 'prefix': l:lm[1],
          \ 'raw_pre_len': len(l:lm[1]),
          \ 'body': l:lm[2],
          \ }
  endif

  " Plain prose line (or list continuation line)
  let l:lead = matchstr(a:line, '^\s*')
  return {
        \ 'kind': 'plain',
        \ 'prefix': l:lead,
        \ 'raw_pre_len': len(l:lead),
        \ 'body': strpart(a:line, len(l:lead)),
        \ }
endfunction

" Locate the Markdown paragraph containing a:lnum, clamped to [a:min_l, a:max_l].
" Returns {} if a:lnum is not on a prose/quote/list paragraph.
function! s:find_paragraph(lnum, min_l, max_l, fenced) abort
  if a:lnum < a:min_l || a:lnum > a:max_l || a:fenced[a:lnum - 1]
    return {}
  endif

  let l:info = s:classify_line(getline(a:lnum))
  if l:info.kind ==# 'skip'
    return {}
  endif

  let l:l1 = a:lnum
  let l:l2 = a:lnum

  if l:info.kind ==# 'quote'
    let l:depth = l:info.depth
    while l:l1 > a:min_l && !a:fenced[l:l1 - 2]
      let l:prev = s:classify_line(getline(l:l1 - 1))
      if l:prev.kind !=# 'quote' || l:prev.depth != l:depth
        break
      endif
      let l:l1 -= 1
    endwhile
    while l:l2 < a:max_l && !a:fenced[l:l2]
      let l:next = s:classify_line(getline(l:l2 + 1))
      if l:next.kind !=# 'quote' || l:next.depth != l:depth
        break
      endif
      let l:l2 += 1
    endwhile
    let l:first_info = s:classify_line(getline(l:l1))
    let l:first_pre = l:first_info.prefix
    let l:cont_pre = l:first_pre
  else
    " Plain line or list item: scan upward to see if we belong to a list item
    let l:kind = l:info.kind
    if l:kind ==# 'plain'
      while l:l1 > a:min_l && !a:fenced[l:l1 - 2]
        let l:prev = s:classify_line(getline(l:l1 - 1))
        if l:prev.kind ==# 'list'
          let l:l1 -= 1
          let l:kind = 'list'
          break
        elseif l:prev.kind ==# 'plain'
          let l:l1 -= 1
        else
          break
        endif
      endwhile
    endif

    " Scan downward across contiguous plain/continuation lines (stop at new list items)
    while l:l2 < a:max_l && !a:fenced[l:l2]
      let l:next = s:classify_line(getline(l:l2 + 1))
      if l:next.kind !=# 'plain'
        break
      endif
      let l:l2 += 1
    endwhile

    let l:first_info = s:classify_line(getline(l:l1))
    if l:kind ==# 'list'
      let l:first_pre = l:first_info.prefix
      let l:cont_pre = repeat(' ', strdisplaywidth(l:first_pre))
    else
      let l:first_pre = l:first_info.prefix
      let l:cont_pre = l:first_pre
    endif
  endif

  let l:pre_lens = []
  let l:bodies = []
  for l:k in range(l:l1, l:l2)
    let l:ci = s:classify_line(getline(l:k))
    call add(l:pre_lens, l:ci.raw_pre_len)
    call add(l:bodies, l:ci.body)
  endfor

  return {
        \ 'l1': l:l1,
        \ 'l2': l:l2,
        \ 'first_pre': l:first_pre,
        \ 'cont_pre': l:cont_pre,
        \ 'pre_lens': l:pre_lens,
        \ 'bodies': l:bodies,
        \ }
endfunction

" Tokenize text on ASCII spaces/tabs while keeping backtick code spans and
" Unicode non-breaking spaces (\u00a0, \u202f) intact.
function! s:tokenize_prose(text) abort
  let l:tokens = []
  let l:cur = ''
  let l:i = 0
  let l:len = len(a:text)
  let l:bt_len = 0

  while l:i < l:len
    let l:ch = a:text[l:i]
    if l:ch ==# '`'
      let l:j = l:i
      while l:j < l:len && a:text[l:j] ==# '`'
        let l:j += 1
      endwhile
      let l:run = l:j - l:i
      if l:bt_len == 0
        " Only open a code span if a matching closing run exists later
        if stridx(a:text, repeat('`', l:run), l:j) >= 0
          let l:bt_len = l:run
        endif
      elseif l:run == l:bt_len
        let l:bt_len = 0
      endif
      let l:cur .= strpart(a:text, l:i, l:run)
      let l:i = l:j
    elseif l:bt_len == 0 && (l:ch ==# ' ' || l:ch ==# "\t")
      if !empty(l:cur)
        call add(l:tokens, l:cur)
        let l:cur = ''
      endif
      let l:i += 1
    else
      let l:cur .= l:ch
      let l:i += 1
    endif
  endwhile

  if !empty(l:cur)
    call add(l:tokens, l:cur)
  endif
  return l:tokens
endfunction

" Build clean single-line text from paragraph body lines (no double spaces)
function! s:join_bodies(bodies) abort
  let l:parts = []
  for l:b in a:bodies
    let l:trimmed = substitute(l:b, '^[ \t]\+\|[ \t]\+$', '', 'g')
    if !empty(l:trimmed)
      call add(l:parts, l:trimmed)
    endif
  endfor
  let l:raw = join(l:parts, ' ')
  return join(s:tokenize_prose(l:raw), ' ')
endfunction

" Resolve effective wrap width for splitting
function! s:resolve_width(explicit_width) abort
  if a:explicit_width > 0
    return a:explicit_width
  endif
  let l:cfg = get(g:, 'prose_markdown_para_width', 0)
  if l:cfg > 0
    return l:cfg
  endif
  return (&textwidth > 0) ? &textwidth : 80
endfunction

" Hard-wrap paragraph body text to a:width columns using strdisplaywidth()
function! s:wrap_body(body, first_pre, cont_pre, width) abort
  let l:tokens = s:tokenize_prose(a:body)
  if empty(l:tokens)
    return [a:first_pre]
  endif

  let l:lines = []
  let l:pre = a:first_pre
  let l:cur = ''
  let l:cur_w = strdisplaywidth(l:pre)

  for l:tok in l:tokens
    let l:tok_w = strdisplaywidth(l:tok)
    if empty(l:cur)
      let l:cur = l:pre . l:tok
      let l:cur_w = strdisplaywidth(l:cur)
    elseif l:cur_w + 1 + l:tok_w <= a:width
      let l:cur .= ' ' . l:tok
      let l:cur_w += 1 + l:tok_w
    else
      call add(l:lines, l:cur)
      let l:pre = a:cont_pre
      let l:cur = l:pre . l:tok
      let l:cur_w = strdisplaywidth(l:cur)
    endif
  endfor

  if !empty(l:cur)
    call add(l:lines, l:cur)
  endif
  return l:lines
endfunction

" Count non-ASCII-whitespace characters in a string (UTF-8 aware)
function! s:count_non_ws(str) abort
  return strchars(substitute(a:str, '[ \t]\+', '', 'g'))
endfunction

" Measure cursor position as [non_ws_before, on_ws] inside a paragraph's body
function! s:save_cursor_offset(para, cur_lnum, cur_col) abort
  let l:non_ws = 0
  let l:on_ws = 0

  for l:k in range(a:para.l1, a:cur_lnum - 1)
    let l:pre = a:para.pre_lens[l:k - a:para.l1]
    let l:non_ws += s:count_non_ws(strpart(getline(l:k), l:pre))
  endfor

  let l:line = getline(a:cur_lnum)
  let l:pre = a:para.pre_lens[a:cur_lnum - a:para.l1]
  let l:rel0 = a:cur_col - 1 - l:pre
  if l:rel0 > 0
    let l:non_ws += s:count_non_ws(strpart(l:line, l:pre, l:rel0))
    let l:ch = matchstr(l:line, '.', a:cur_col - 1)
    let l:on_ws = (l:ch ==# ' ' || l:ch ==# "\t") ? 1 : 0
  endif

  return [l:non_ws, l:on_ws]
endfunction

" Restore cursor to the matching character offset inside a:new_lines
function! s:restore_cursor_offset(l1, new_lines, first_pre_len, cont_pre_len, non_ws, on_ws) abort
  let l:seen = 0
  for l:idx in range(0, len(a:new_lines) - 1)
    let l:line = a:new_lines[l:idx]
    let l:pre = (l:idx == 0) ? a:first_pre_len : a:cont_pre_len
    let l:pos = l:pre
    let l:len = len(l:line)

    while l:pos < l:len
      let l:ch = matchstr(l:line, '.', l:pos)
      let l:is_ws = (l:ch ==# ' ' || l:ch ==# "\t")
      if l:seen == a:non_ws
        if a:on_ws || !l:is_ws
          call cursor(a:l1 + l:idx, l:pos + 1)
          return
        endif
      endif
      if !l:is_ws
        let l:seen += 1
      endif
      let l:pos += len(l:ch)
    endwhile
  endfor

  " Fallback: end of last line
  let l:last_lnum = a:l1 + len(a:new_lines) - 1
  let l:last_line = a:new_lines[-1]
  let l:last_col = max([1, len(l:last_line)])
  call cursor(l:last_lnum, l:last_col)
endfunction

" Replace buffer lines [a:l1, a:l2] with a:new_lines without touching registers
" or creating extra blank lines; returns 1 if buffer changed, 0 otherwise.
function! s:replace_lines(l1, l2, new_lines) abort
  let l:old_lines = getline(a:l1, a:l2)
  if l:old_lines ==# a:new_lines
    return 0
  endif

  let l:old_n = len(l:old_lines)
  let l:new_n = len(a:new_lines)

  if l:new_n == l:old_n
    call setline(a:l1, a:new_lines)
  elseif l:new_n > l:old_n
    call setline(a:l1, a:new_lines[0 : l:old_n - 1])
    call append(a:l2, a:new_lines[l:old_n : ])
  else
    call setline(a:l1, a:new_lines)
    silent execute (a:l1 + l:new_n) . ',' . a:l2 . 'delete _'
  endif
  return 1
endfunction

" Toggle the paragraph under the cursor between single-line and hard-wrapped
" multi-line form. When a:width > 0, always split/reflow to a:width columns.
function! prose_markdown#paragraph#toggle_current(width) abort
  let l:cur_lnum = line('.')
  let l:cur_col = col('.')
  let l:total = line('$')
  let l:fenced = s:fenced_lines(l:total)
  let l:para = s:find_paragraph(l:cur_lnum, 1, l:total, l:fenced)
  if empty(l:para)
    return
  endif

  let [l:non_ws, l:on_ws] = s:save_cursor_offset(l:para, l:cur_lnum, l:cur_col)
  let l:body = s:join_bodies(l:para.bodies)

  if a:width > 0 || l:para.l1 == l:para.l2
    let l:eff_width = s:resolve_width(a:width)
    let l:result = s:wrap_body(l:body, l:para.first_pre, l:para.cont_pre, l:eff_width)
  else
    let l:result = [l:para.first_pre . l:body]
  endif

  if s:replace_lines(l:para.l1, l:para.l2, l:result)
    call s:restore_cursor_offset(l:para.l1, l:result, len(l:para.first_pre), len(l:para.cont_pre), l:non_ws, l:on_ws)
  endif
endfunction

" Toggle every Markdown paragraph inside [a:l1, a:l2] uniformly:
" - If a:width > 0: split/reflow all paragraphs to a:width columns.
" - Otherwise: if any paragraph in range is multi-line, join all paragraphs;
"   if all paragraphs are single-line, split all paragraphs.
function! s:toggle_range(l1, l2, width) abort
  let l:l1 = a:l1
  let l:l2 = a:l2
  if l:l1 > l:l2
    let [l:l1, l:l2] = [l:l2, l:l1]
  endif

  let l:fenced = s:fenced_lines(l:l2)
  let l:mode = 'split'

  if a:width <= 0
    let l:scan = l:l1
    while l:scan <= l:l2
      let l:p = s:find_paragraph(l:scan, l:l1, l:l2, l:fenced)
      if empty(l:p)
        let l:scan += 1
      else
        if l:p.l2 > l:p.l1
          let l:mode = 'join'
          break
        endif
        let l:scan = l:p.l2 + 1
      endif
    endwhile
  endif

  let l:eff_width = (l:mode ==# 'split') ? s:resolve_width(a:width) : 0
  let l:out = []
  let l:k = l:l1

  while l:k <= l:l2
    let l:para = s:find_paragraph(l:k, l:l1, l:l2, l:fenced)
    if empty(l:para)
      call add(l:out, getline(l:k))
      let l:k += 1
    else
      let l:body = s:join_bodies(l:para.bodies)
      if l:mode ==# 'join'
        call add(l:out, l:para.first_pre . l:body)
      else
        call extend(l:out, s:wrap_body(l:body, l:para.first_pre, l:para.cont_pre, l:eff_width))
      endif
      let l:k = l:para.l2 + 1
    endif
  endwhile

  call s:replace_lines(l:l1, l:l2, l:out)
  call cursor(l:l1, 1)
endfunction

function! prose_markdown#paragraph#toggle_visual(width) abort
  call s:toggle_range(line("'<"), line("'>"), a:width)
endfunction

" Ex command entry point (range = 0 toggles current paragraph; explicit range toggles all paragraphs in range)
function! prose_markdown#paragraph#cmd_toggle(range_given, l1, l2, ...) abort
  let l:width = (a:0 > 0 && !empty(a:1)) ? str2nr(a:1) : 0
  if a:range_given
    call s:toggle_range(a:l1, a:l2, l:width)
  else
    call prose_markdown#paragraph#toggle_current(l:width)
  endif
endfunction

" Register buffer-local paragraph toggle command and keybinding
function! prose_markdown#paragraph#setup_buffer() abort
  command! -buffer -range -nargs=? MdParaToggle call prose_markdown#paragraph#cmd_toggle(<range>, <line1>, <line2>, <f-args>)

  let l:toggle_key = get(g:, 'prose_markdown_para_toggle_key', '<Leader>p')
  if !empty(l:toggle_key)
    execute printf('nnoremap <buffer> <silent> %s :<C-u>call prose_markdown#paragraph#toggle_current(v:count)<CR>', l:toggle_key)
    execute printf('xnoremap <buffer> <silent> %s :<C-u>call prose_markdown#paragraph#toggle_visual(v:count)<CR>', l:toggle_key)
  endif
endfunction
