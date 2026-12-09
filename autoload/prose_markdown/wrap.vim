" autoload/prose_markdown/wrap.vim
" Compound-word and visual-selection toggle wrapper for vim-prose-markdown

" Default formats (each entry can be overridden via g:prose_markdown_wrap_formats)
" Set 'lhs' or 'ilhs' to '' in user config to disable a specific mapping.
let s:default_formats = {
      \ 'bold':       {'open': '**',       'close': '**',       'lhs': '<Leader>b', 'ilhs': ''},
      \ 'italic':     {'open': '*',        'close': '*',        'lhs': '<Leader>i', 'ilhs': ''},
      \ 'strike':     {'open': '~~',       'close': '~~',       'lhs': '<Leader>s', 'ilhs': ''},
      \ 'code':       {'open': '`',        'close': '`',        'lhs': '<Leader>c', 'ilhs': ''},
      \ 'comment':    {'open': '<!-- ',    'close': ' -->',     'lhs': '<Leader>k', 'ilhs': ''},
      \ 'parens':     {'open': '(',        'close': ')',        'lhs': '<Leader>(', 'ilhs': ''},
      \ 'brackets':   {'open': '[',        'close': ']',        'lhs': '<Leader>[', 'ilhs': ''},
      \ 'guillemets': {'open': "«\u00a0",  'close': "\u00a0»",  'lhs': '<Leader>g', 'ilhs': ''},
      \ 'math':       {'open': '$',        'close': '$',        'lhs': '<Leader>m', 'ilhs': ''},
      \ 'math_block': {'open': '$$',       'close': '$$',       'lhs': '<Leader>M', 'ilhs': ''},
      \ }

" Count consecutive occurrences of a single ASCII char at the end of a string
function! s:CountTrailing(str, char) abort
  let l:n = 0
  let l:i = len(a:str) - 1
  while l:i >= 0 && a:str[l:i] ==# a:char
    let l:n += 1
    let l:i -= 1
  endwhile
  return l:n
endfunction

" Count consecutive occurrences of a single ASCII char at the start of a string
function! s:CountLeading(str, char) abort
  let l:n = 0
  let l:len = len(a:str)
  while l:n < l:len && a:str[l:n] ==# a:char
    let l:n += 1
  endwhile
  return l:n
endfunction

" Check whether 'before' ends with 'open' and 'after' starts with 'close'
function! s:IsWrapped(before, after, open, close) abort
  let l:olen = len(a:open)
  let l:clen = len(a:close)
  if len(a:before) < l:olen || len(a:after) < l:clen
    return 0
  endif
  if strpart(a:before, len(a:before) - l:olen, l:olen) !=# a:open
        \ || strpart(a:after, 0, l:clen) !=# a:close
    return 0
  endif
  " Prevent single '*', '_', or '$' from unwrapping '**', '__', or '$$'
  if (a:open ==# '*' && a:close ==# '*')
        \ || (a:open ==# '_' && a:close ==# '_')
        \ || (a:open ==# '$' && a:close ==# '$')
    let l:left_n = s:CountTrailing(a:before, a:open)
    let l:right_n = s:CountLeading(a:after, a:close)
    return (l:left_n % 2 == 1) && (l:right_n % 2 == 1)
  endif
  return 1
endfunction

" Return merged format dictionary (user overrides take precedence)
function! prose_markdown#wrap#get_formats() abort
  let l:formats = deepcopy(s:default_formats)
  let l:user = get(g:, 'prose_markdown_wrap_formats', {})
  for [l:name, l:cfg] in items(l:user)
    if has_key(l:formats, l:name)
      call extend(l:formats[l:name], l:cfg)
    else
      let l:formats[l:name] = copy(l:cfg)
    endif
  endfor
  return l:formats
endfunction

" Toggle delimiters around the compound word under cursor
function! prose_markdown#wrap#word(name, mode) abort
  let l:formats = prose_markdown#wrap#get_formats()
  if !has_key(l:formats, a:name)
    return
  endif
  let l:open = l:formats[a:name].open
  let l:close = l:formats[a:name].close

  let l:lnum = line('.')
  let l:col = col('.')
  let l:col0 = l:col - 1
  let l:line = getline(l:lnum)

  " Match keyword sequences chained by configured internal connectors.
  " Exclude '_' from base keyword atoms so leading/trailing '_' delimiters
  " are not absorbed into the word match, while internal '_' still connects
  " compound words (e.g. snake_case) via prose_markdown_word_connectors.
  let l:conn = escape(get(g:, 'prose_markdown_word_connectors', '-_.:'), ']\^-')
  let l:kw = '\%(\k\&[^_]\)'
  let l:pattern = l:kw . '\+\%([' . l:conn . ']\+' . l:kw . '\+\)*'

  let l:pos = 0
  let l:found = 0
  while l:pos < len(l:line)
    let [l:match, l:start, l:end] = matchstrpos(l:line, l:pattern, l:pos)
    if l:start == -1
      break
    endif
    if (a:mode ==# 'n' && l:start <= l:col0 && l:col0 < l:end)
          \ || (a:mode ==# 'i' && l:start <= l:col0 && l:col0 <= l:end)
      let l:found = 1
      break
    endif
    let l:pos = l:end
  endwhile

  if !l:found
    return
  endif

  let l:before = strpart(l:line, 0, l:start)
  let l:after = strpart(l:line, l:end)

  if s:IsWrapped(l:before, l:after, l:open, l:close)
    " Unwrap: strip surrounding delimiters
    let l:new_before = strpart(l:before, 0, len(l:before) - len(l:open))
    let l:new_after = strpart(l:after, len(l:close))
    call setline(l:lnum, l:new_before . l:match . l:new_after)
    call cursor(l:lnum, max([1, l:col - len(l:open)]))
  else
    " Wrap: add delimiters around compound word
    call setline(l:lnum, l:before . l:open . l:match . l:close . l:after)
    if a:mode ==# 'i' && l:col0 == l:end
      call cursor(l:lnum, l:col + len(l:open) + len(l:close))
    else
      call cursor(l:lnum, l:col + len(l:open))
    endif
  endif
endfunction

" Toggle delimiters around current Visual selection (single-line or multi-line)
function! prose_markdown#wrap#visual(name) abort
  let l:formats = prose_markdown#wrap#get_formats()
  if !has_key(l:formats, a:name)
    return
  endif
  let l:open = l:formats[a:name].open
  let l:close = l:formats[a:name].close
  let l:olen = len(l:open)
  let l:clen = len(l:close)

  let [l:l1, l:c1] = getpos("'<")[1:2]
  let [l:l2, l:c2] = getpos("'>")[1:2]

  let l:first_line = getline(l:l1)
  let l:last_line = getline(l:l2)
  let l:char_len = len(matchstr(l:last_line, '.', l:c2 - 1))
  let l:end_byte = min([len(l:last_line), l:c2 - 1 + l:char_len])

  if l:l1 == l:l2
    let l:before = strpart(l:first_line, 0, l:c1 - 1)
    let l:sel = strpart(l:first_line, l:c1 - 1, l:end_byte - (l:c1 - 1))
    let l:after = strpart(l:first_line, l:end_byte)

    if len(l:sel) >= l:olen + l:clen
          \ && strpart(l:sel, 0, l:olen) ==# l:open
          \ && strpart(l:sel, len(l:sel) - l:clen, l:clen) ==# l:close
      " Selection itself includes the delimiters -> unwrap inside
      let l:inner = strpart(l:sel, l:olen, len(l:sel) - l:olen - l:clen)
      call setline(l:l1, l:before . l:inner . l:after)
      call cursor(l:l1, l:c1)
    elseif s:IsWrapped(l:before, l:after, l:open, l:close)
      " Delimiters sit immediately outside the selection -> unwrap outside
      let l:new_before = strpart(l:before, 0, len(l:before) - l:olen)
      let l:new_after = strpart(l:after, l:clen)
      call setline(l:l1, l:new_before . l:sel . l:new_after)
      call cursor(l:l1, max([1, l:c1 - l:olen]))
    else
      " Wrap selection
      call setline(l:l1, l:before . l:open . l:sel . l:close . l:after)
      call cursor(l:l1, l:c1 + l:olen)
    endif
  else
    let l:before = strpart(l:first_line, 0, l:c1 - 1)
    let l:head = strpart(l:first_line, l:c1 - 1)
    let l:tail = strpart(l:last_line, 0, l:end_byte)
    let l:after = strpart(l:last_line, l:end_byte)

    if len(l:head) >= l:olen && len(l:tail) >= l:clen
          \ && strpart(l:head, 0, l:olen) ==# l:open
          \ && strpart(l:tail, len(l:tail) - l:clen, l:clen) ==# l:close
      call setline(l:l1, l:before . strpart(l:head, l:olen))
      call setline(l:l2, strpart(l:tail, 0, len(l:tail) - l:clen) . l:after)
      call cursor(l:l1, l:c1)
    elseif s:IsWrapped(l:before, l:after, l:open, l:close)
      call setline(l:l1, strpart(l:before, 0, len(l:before) - l:olen) . l:head)
      call setline(l:l2, l:tail . strpart(l:after, l:clen))
      call cursor(l:l1, max([1, l:c1 - l:olen]))
    else
      call setline(l:l1, l:before . l:open . l:head)
      call setline(l:l2, l:tail . l:close . l:after)
      call cursor(l:l1, l:c1 + l:olen)
    endif
  endif
endfunction

" Register buffer-local mappings for all enabled formats
function! prose_markdown#wrap#setup_mappings() abort
  let l:formats = prose_markdown#wrap#get_formats()
  for [l:name, l:cfg] in items(l:formats)
    let l:lhs = get(l:cfg, 'lhs', '')
    if !empty(l:lhs)
      execute printf('nnoremap <buffer> <silent> %s :call prose_markdown#wrap#word(%s, ''n'')<CR>',
            \ l:lhs, string(l:name))
      execute printf('xnoremap <buffer> <silent> %s :<C-u>call prose_markdown#wrap#visual(%s)<CR>',
            \ l:lhs, string(l:name))
    endif
    let l:ilhs = get(l:cfg, 'ilhs', '')
    if !empty(l:ilhs)
      execute printf('inoremap <buffer> <silent> %s <C-o>:call prose_markdown#wrap#word(%s, ''i'')<CR>',
            \ l:ilhs, string(l:name))
    endif
  endfor
endfunction