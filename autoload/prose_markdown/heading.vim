" vim-prose-markdown - Markdown ATX heading level controls
" Location: autoload/prose_markdown/heading.vim
" License: MIT

" Parse a line into [level, old_prefix_len, rest].
" Recognized ATX headings start at column 0 with 1..6 '#' followed by whitespace
" or end of line. Plain lines report level 0 and strip leading indentation only
" when promoted to a heading.
function! s:parse_heading(line) abort
  let l:m = matchlist(a:line, '^\(#\{1,6}\)\(\s\+\|$\)\(.*\)$')
  if !empty(l:m)
    return [len(l:m[1]), len(l:m[1]) + len(l:m[2]), l:m[3]]
  endif
  let l:lead = matchstr(a:line, '^\s*')
  return [0, len(l:lead), strpart(a:line, len(l:lead))]
endfunction

" Format a line with the requested ATX heading level (0 = plain text)
function! s:format_heading(level, rest) abort
  if a:level <= 0
    return a:rest
  endif
  return repeat('#', a:level) . ' ' . a:rest
endfunction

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

" Extract a single repeatable key character from a configured mapping LHS
function! s:extract_repeat_char(lhs, fallback) abort
  if empty(a:lhs)
    return a:fallback
  endif
  let l:m = matchlist(a:lhs, '<[A-Za-z]-\([^<>]\)>$')
  if !empty(l:m)
    return l:m[1]
  endif
  if a:lhs =~# '>$'
    return a:fallback
  endif
  let l:last = strcharpart(a:lhs, strchars(a:lhs) - 1, 1)
  return (l:last =~# '^\S$') ? l:last : a:fallback
endfunction

" Return [inc_char, dec_char] used inside the transient repeat submode
function! s:get_repeat_chars() abort
  let l:inc = s:extract_repeat_char(get(g:, 'prose_markdown_heading_inc_key', '<Leader>h'), 'h')
  let l:dec = s:extract_repeat_char(get(g:, 'prose_markdown_heading_dec_key', '<Leader>H'), 'H')
  if l:inc ==# l:dec
    return ['h', 'H']
  endif
  return [l:inc, l:dec]
endfunction

" Display a single-line transient prompt without triggering hit-enter
function! s:echo_prompt(msg) abort
  let l:max_w = max([10, &columns - 12])
  let l:text = a:msg
  if strdisplaywidth(l:text) > l:max_w
    let l:text = strcharpart(l:text, 0, l:max_w - 1) . '…'
  endif
  echohl ModeMsg
  echon l:text
  echohl None
endfunction

function! s:echo_normal_status(lnum, inc_char, dec_char) abort
  let [l:lvl, l:old_pre, l:rest] = s:parse_heading(getline(a:lnum))
  let l:lang = get(g:, 'prose_markdown_lang', 'en')
  if l:lang ==# 'fr'
    let l:badge = (l:lvl > 0) ? repeat('#', l:lvl) : 'texte'
    let l:msg = printf('-- Titre : %s  (%s: +#, %s: -#, 1-6: niveau, 0: effacer, Esc: fin) --',
          \ l:badge, a:inc_char, a:dec_char)
  else
    let l:badge = (l:lvl > 0) ? repeat('#', l:lvl) : 'plain'
    let l:msg = printf('-- Heading: %s  (%s: +#, %s: -#, 1-6: level, 0: clear, Esc: done) --',
          \ l:badge, a:inc_char, a:dec_char)
  endif
  call s:echo_prompt(l:msg)
endfunction

function! s:echo_visual_status(n_targets, inc_char, dec_char) abort
  let l:lang = get(g:, 'prose_markdown_lang', 'en')
  if l:lang ==# 'fr'
    let l:lbl = a:n_targets . (a:n_targets > 1 ? ' lignes' : ' ligne')
    let l:msg = printf('-- Titres (%s)  (%s: +#, %s: -#, 1-6: niveau, 0: effacer, Esc: fin) --',
          \ l:lbl, a:inc_char, a:dec_char)
  else
    let l:lbl = a:n_targets . (a:n_targets > 1 ? ' lines' : ' line')
    let l:msg = printf('-- Headings (%s)  (%s: +#, %s: -#, 1-6: level, 0: clear, Esc: done) --',
          \ l:lbl, a:inc_char, a:dec_char)
  endif
  call s:echo_prompt(l:msg)
endfunction

" Apply a new heading level to a single line while preserving cursor position
function! s:apply_level(lnum, new_lvl) abort
  let l:line = getline(a:lnum)
  let [l:old_lvl, l:old_pre, l:rest] = s:parse_heading(l:line)
  if a:new_lvl == l:old_lvl
    return
  endif

  let l:col = col('.')
  let l:new_line = s:format_heading(a:new_lvl, l:rest)
  let l:new_pre = (a:new_lvl > 0) ? (a:new_lvl + 1) : 0

  call setline(a:lnum, l:new_line)

  if l:old_lvl == 0 && l:old_pre > 0 && l:col <= l:old_pre && a:new_lvl > 0
    let l:new_col = l:new_pre + 1
  else
    let l:new_col = max([1, l:col + l:new_pre - l:old_pre])
  endif
  call cursor(a:lnum, l:new_col)
endfunction

" Adjust a single line: delta > 0 increases/sets/toggles, delta < 0 decreases, delta == 0 clears
function! s:step_line(lnum, delta, count) abort
  let [l:lvl, l:old_pre, l:rest] = s:parse_heading(getline(a:lnum))

  if a:delta > 0
    if a:count > 0
      let l:target = min([6, a:count])
      let l:new_lvl = (l:lvl == l:target) ? 0 : l:target
    else
      let l:new_lvl = min([6, l:lvl + 1])
    endif
  elseif a:delta < 0
    let l:step = (a:count > 0) ? a:count : 1
    let l:new_lvl = max([0, l:lvl - l:step])
  else
    let l:new_lvl = 0
  endif

  call s:apply_level(a:lnum, l:new_lvl)
endfunction

" Transient repeatable loop for Normal mode: press h/H (or 1-6, 0) repeatedly
" without retyping <Leader>; any other key exits and runs normally.
function! s:repeat_normal(lnum, start_tick) abort
  let [l:inc_char, l:dec_char] = s:get_repeat_chars()
  let l:had_change = (b:changedtick != a:start_tick)
  try
    while 1
      redraw
      call s:echo_normal_status(a:lnum, l:inc_char, l:dec_char)
      let l:raw = getchar()
      let l:key = (type(l:raw) == v:t_number) ? nr2char(l:raw) : l:raw

      if l:key ==# l:inc_char
        if l:had_change | silent! undojoin | endif
        call s:step_line(a:lnum, 1, 0)
      elseif l:key ==# l:dec_char
        if l:had_change | silent! undojoin | endif
        call s:step_line(a:lnum, -1, 0)
      elseif l:key =~# '^[1-6]$'
        if l:had_change | silent! undojoin | endif
        call s:step_line(a:lnum, 1, str2nr(l:key))
      elseif l:key ==# '0'
        if l:had_change | silent! undojoin | endif
        call s:step_line(a:lnum, 0, 0)
      elseif l:key ==# "\<Esc>" || l:key ==# "\<CR>" || l:key ==# "\<C-c>"
        break
      else
        call feedkeys(l:key, 'mi')
        break
      endif

      if b:changedtick != a:start_tick
        let l:had_change = 1
      endif
    endwhile
  catch /^Vim:Interrupt$/
  finally
    redraw
    echo ''
  endtry
endfunction

" Increase heading depth (+1 '#'), or set/toggle exact level when a:count > 0
function! prose_markdown#heading#increase(count) abort
  let l:lnum = line('.')
  let l:start_tick = b:changedtick
  call s:step_line(l:lnum, 1, a:count)
  if a:count == 0 && get(g:, 'prose_markdown_heading_repeat', 1)
    call s:repeat_normal(l:lnum, l:start_tick)
  endif
endfunction

" Decrease heading depth (-1 '#', or -a:count '#' when a:count > 0)
function! prose_markdown#heading#decrease(count) abort
  let l:lnum = line('.')
  let l:start_tick = b:changedtick
  call s:step_line(l:lnum, -1, a:count)
  if a:count == 0 && get(g:, 'prose_markdown_heading_repeat', 1)
    call s:repeat_normal(l:lnum, l:start_tick)
  endif
endfunction

" Insert-mode wrappers (invoked via <C-r>= so Insert mode and EOL cursor stay intact)
function! prose_markdown#heading#insert_increase() abort
  call s:step_line(line('.'), 1, 0)
  return ''
endfunction

function! prose_markdown#heading#insert_decrease() abort
  call s:step_line(line('.'), -1, 0)
  return ''
endfunction

" Collect target line numbers for a Visual selection:
" - If any non-fenced line in l1..l2 is an ATX heading, target only those headings.
" - Otherwise (for increase), target non-blank non-fenced lines (or a single blank line).
function! s:collect_visual_targets(l1, l2, fenced, include_plain) abort
  let l:headings = []
  let l:plains = []
  let l:single_line = (a:l1 == a:l2)

  for l:lnum in range(a:l1, a:l2)
    if a:fenced[l:lnum - 1]
      continue
    endif
    let l:line = getline(l:lnum)
    let [l:lvl, l:old_pre, l:rest] = s:parse_heading(l:line)
    if l:lvl > 0
      call add(l:headings, l:lnum)
    elseif a:include_plain && (l:single_line || l:line !~# '^\s*$')
      call add(l:plains, l:lnum)
    endif
  endfor

  if !empty(l:headings)
    return l:headings
  endif
  return a:include_plain ? l:plains : []
endfunction

" Apply a heading step to a list of target line numbers in a single buffer update
function! s:apply_visual_step(targets, delta, count) abort
  if empty(a:targets)
    return
  endif

  let l:l1 = a:targets[0]
  let l:l2 = a:targets[-1]
  let l:target_set = {}
  for l:t in a:targets
    let l:target_set[l:t] = 1
  endfor

  let l:target_lvl = (a:delta > 0 && a:count > 0) ? min([6, a:count]) : 0
  let l:toggle_off = 0
  if l:target_lvl > 0
    let l:toggle_off = 1
    for l:t in a:targets
      let [l:lvl, l:old_pre, l:rest] = s:parse_heading(getline(l:t))
      if l:lvl != l:target_lvl
        let l:toggle_off = 0
        break
      endif
    endfor
  endif

  let l:lines = getline(l:l1, l:l2)
  let l:new_lines = []
  let l:changed = 0
  let l:dec_step = (a:count > 0) ? a:count : 1

  for l:i in range(0, len(l:lines) - 1)
    let l:lnum = l:l1 + l:i
    let l:orig = l:lines[l:i]
    if !has_key(l:target_set, l:lnum)
      call add(l:new_lines, l:orig)
      continue
    endif

    let [l:lvl, l:old_pre, l:rest] = s:parse_heading(l:orig)
    if a:delta > 0
      if l:target_lvl > 0
        let l:new_lvl = l:toggle_off ? 0 : l:target_lvl
      else
        let l:new_lvl = min([6, l:lvl + 1])
      endif
    elseif a:delta < 0
      let l:new_lvl = max([0, l:lvl - l:dec_step])
    else
      let l:new_lvl = 0
    endif

    if l:new_lvl != l:lvl
      call add(l:new_lines, s:format_heading(l:new_lvl, l:rest))
      let l:changed = 1
    else
      call add(l:new_lines, l:orig)
    endif
  endfor

  if l:changed
    call setline(l:l1, l:new_lines)
  endif
endfunction

" Transient repeatable loop for Visual mode over the originally targeted lines
function! s:repeat_visual(targets, start_tick) abort
  let [l:inc_char, l:dec_char] = s:get_repeat_chars()
  let l:had_change = (b:changedtick != a:start_tick)
  try
    while 1
      redraw
      call s:echo_visual_status(len(a:targets), l:inc_char, l:dec_char)
      let l:raw = getchar()
      let l:key = (type(l:raw) == v:t_number) ? nr2char(l:raw) : l:raw

      if l:key ==# l:inc_char
        if l:had_change | silent! undojoin | endif
        call s:apply_visual_step(a:targets, 1, 0)
      elseif l:key ==# l:dec_char
        if l:had_change | silent! undojoin | endif
        call s:apply_visual_step(a:targets, -1, 0)
      elseif l:key =~# '^[1-6]$'
        if l:had_change | silent! undojoin | endif
        call s:apply_visual_step(a:targets, 1, str2nr(l:key))
      elseif l:key ==# '0'
        if l:had_change | silent! undojoin | endif
        call s:apply_visual_step(a:targets, 0, 0)
      elseif l:key ==# "\<Esc>" || l:key ==# "\<CR>" || l:key ==# "\<C-c>"
        break
      else
        call feedkeys(l:key, 'mi')
        break
      endif

      if b:changedtick != a:start_tick
        let l:had_change = 1
      endif
    endwhile
  catch /^Vim:Interrupt$/
  finally
    redraw
    echo ''
  endtry
endfunction

" Visual-mode increase / direct level set
function! prose_markdown#heading#visual_increase(count) abort
  let l:l1 = line("'<")
  let l:l2 = line("'>")
  if l:l1 > l:l2
    let [l:l1, l:l2] = [l:l2, l:l1]
  endif

  let l:start_tick = b:changedtick
  let l:fenced = s:fenced_lines(l:l2)
  let l:targets = s:collect_visual_targets(l:l1, l:l2, l:fenced, 1)
  call s:apply_visual_step(l:targets, 1, a:count)
  call cursor(l:l1, 1)

  if a:count == 0 && !empty(l:targets) && get(g:, 'prose_markdown_heading_repeat', 1)
    call s:repeat_visual(l:targets, l:start_tick)
  endif
endfunction

" Visual-mode decrease: remove 1 '#' (or a:count '#'s) from all headings in
" the selection outside fenced code blocks.
function! prose_markdown#heading#visual_decrease(count) abort
  let l:l1 = line("'<")
  let l:l2 = line("'>")
  if l:l1 > l:l2
    let [l:l1, l:l2] = [l:l2, l:l1]
  endif

  let l:start_tick = b:changedtick
  let l:fenced = s:fenced_lines(l:l2)
  let l:targets = s:collect_visual_targets(l:l1, l:l2, l:fenced, 0)
  call s:apply_visual_step(l:targets, -1, a:count)
  call cursor(l:l1, 1)

  if a:count == 0 && !empty(l:targets) && get(g:, 'prose_markdown_heading_repeat', 1)
    call s:repeat_visual(l:targets, l:start_tick)
  endif
endfunction

" Register buffer-local heading keybindings
function! prose_markdown#heading#setup_buffer() abort
  let l:inc_key = get(g:, 'prose_markdown_heading_inc_key', '<Leader>h')
  if !empty(l:inc_key)
    execute printf('nnoremap <buffer> <silent> %s :<C-u>call prose_markdown#heading#increase(v:count)<CR>', l:inc_key)
    execute printf('xnoremap <buffer> <silent> %s :<C-u>call prose_markdown#heading#visual_increase(v:count)<CR>', l:inc_key)
  endif

  let l:dec_key = get(g:, 'prose_markdown_heading_dec_key', '<Leader>H')
  if !empty(l:dec_key)
    execute printf('nnoremap <buffer> <silent> %s :<C-u>call prose_markdown#heading#decrease(v:count)<CR>', l:dec_key)
    execute printf('xnoremap <buffer> <silent> %s :<C-u>call prose_markdown#heading#visual_decrease(v:count)<CR>', l:dec_key)
  endif

  let l:inc_ikey = get(g:, 'prose_markdown_heading_inc_ikey', '<C-g>h')
  if !empty(l:inc_ikey)
    execute printf('inoremap <buffer> <silent> %s <C-r>=prose_markdown#heading#insert_increase()<CR>', l:inc_ikey)
  endif

  let l:dec_ikey = get(g:, 'prose_markdown_heading_dec_ikey', '<C-g>H')
  if !empty(l:dec_ikey)
    execute printf('inoremap <buffer> <silent> %s <C-r>=prose_markdown#heading#insert_decrease()<CR>', l:dec_ikey)
  endif
endfunction
