" vim-prose-markdown - Pipe table alignment, compaction, visual truncation, cell navigation, and popup
" Location: autoload/prose_markdown/table.vim
" License: MIT

" ============================================================================
" Highlighting & text property setup
" ============================================================================
function! s:EnsureHighlightAndPropType() abort
  highlight default ProseMarkdownTableTruncate ctermfg=Red guifg=#e06c75 cterm=bold gui=bold
  if has('textprop') && empty(prop_type_get('ProseMdTableTrunc'))
    call prop_type_add('ProseMdTableTrunc', {'highlight': 'ProseMarkdownTableTruncate'})
  endif
endfunction

" ============================================================================
" Saved mapping helpers (preserve user vimrc / wrap.vim mappings outside tables)
" ============================================================================
function! s:ExpandTermcodes(str) abort
  return substitute(a:str, '<[^<> \t]\+>', '\=eval(''"\'' . submatch(0) . ''"'')', 'g')
endfunction

function! s:SaveExistingMap(key) abort
  if !exists('b:prose_md_table_saved_maps')
    let b:prose_md_table_saved_maps = {}
  endif
  let l:info = maparg(a:key, 'n', 0, 1)
  if !empty(l:info)
    let b:prose_md_table_saved_maps[a:key] = l:info
  endif
endfunction

function! s:ReplaySavedMap(key, fallback_keys) abort
  let l:saved = get(get(b:, 'prose_md_table_saved_maps', {}), a:key, {})
  if !empty(l:saved)
    let l:keys = l:saved.expr ? eval(l:saved.rhs) : s:ExpandTermcodes(l:saved.rhs)
    call feedkeys(l:keys, l:saved.noremap ? 'n' : 'm')
  elseif !empty(a:fallback_keys)
    call feedkeys(a:fallback_keys, 'n')
  endif
endfunction

" ============================================================================
" Parsing helpers
" ============================================================================

" Check if a line looks like a GFM pipe table row
function! s:IsTableLine(line) abort
  return a:line =~# '^\s*|'
endfunction

" Split a pipe table row into trimmed cells, respecting escaped pipes \| and inline code `...`
function! s:SplitCells(line) abort
  let l:trimmed = substitute(a:line, '^\s*|', '', '')
  let l:trimmed = substitute(l:trimmed, '|\s*$', '', '')

  let l:cells = []
  let l:cur = ''
  let l:in_code = 0
  let l:i = 0
  let l:n = strlen(l:trimmed)

  while l:i < l:n
    let l:ch = l:trimmed[l:i]
    if l:ch ==# '\' && l:i + 1 < l:n && l:trimmed[l:i + 1] ==# '|'
      let l:cur .= '\|'
      let l:i += 2
      continue
    elseif l:ch ==# '`'
      let l:in_code = !l:in_code
      let l:cur .= l:ch
    elseif l:ch ==# '|' && !l:in_code
      " Trim ASCII spaces/tabs only (preserve NBSP \u00a0)
      call add(l:cells, substitute(l:cur, '^[ \t]\+\|[ \t]\+$', '', 'g'))
      let l:cur = ''
    else
      let l:cur .= l:ch
    endif
    let l:i += 1
  endwhile

  call add(l:cells, substitute(l:cur, '^[ \t]\+\|[ \t]\+$', '', 'g'))
  return l:cells
endfunction

" Check if parsed cells form a valid GFM separator row (---, :---, ---:, :---:)
function! s:IsSeparatorRow(cells) abort
  if empty(a:cells)
    return 0
  endif
  for l:cell in a:cells
    if l:cell !~# '^:\?-\+:\?$'
      return 0
    endif
  endfor
  return 1
endfunction

" Parse column alignments from separator cells ('left', 'left_explicit', 'right', 'center')
function! s:ParseAlignments(sep_cells, ncols) abort
  let l:aligns = []
  for l:c in range(0, a:ncols - 1)
    let l:cell = get(a:sep_cells, l:c, '---')
    if l:cell =~# '^:-\+:$'
      call add(l:aligns, 'center')
    elseif l:cell =~# '^-\+:$'
      call add(l:aligns, 'right')
    elseif l:cell =~# '^:-\+$'
      call add(l:aligns, 'left_explicit')
    else
      call add(l:aligns, 'left')
    endif
  endfor
  return l:aligns
endfunction

" Find contiguous pipe table bounds around a given line number; return [start, end] or [0, 0]
function! s:FindTableBounds(lnum) abort
  if !s:IsTableLine(getline(a:lnum))
    return [0, 0]
  endif

  let l:start = a:lnum
  while l:start > 1 && s:IsTableLine(getline(l:start - 1))
    let l:start -= 1
  endwhile

  let l:last = line('$')
  let l:end = a:lnum
  while l:end < l:last && s:IsTableLine(getline(l:end + 1))
    let l:end += 1
  endwhile

  if l:end - l:start + 1 < 2
    return [0, 0]
  endif

  if !s:IsSeparatorRow(s:SplitCells(getline(l:start + 1)))
    return [0, 0]
  endif

  return [l:start, l:end]
endfunction

" Parse a table spanning [start_lnum, end_lnum] into a structured dictionary
function! s:ParseTable(start_lnum, end_lnum) abort
  let l:raw_lines = getline(a:start_lnum, a:end_lnum)
  let l:indent = matchstr(l:raw_lines[0], '^\s*')
  let l:rows = []
  let l:ncols = 0

  for l:line in l:raw_lines
    let l:cells = s:SplitCells(l:line)
    if len(l:cells) > l:ncols
      let l:ncols = len(l:cells)
    endif
    call add(l:rows, l:cells)
  endfor

  " Pad short rows to uniform column count
  for l:r in range(0, len(l:rows) - 1)
    while len(l:rows[l:r]) < l:ncols
      call add(l:rows[l:r], '')
    endwhile
  endfor

  let l:aligns = s:ParseAlignments(l:rows[1], l:ncols)

  " Natural display widths (excluding separator row; minimum 3 for '---')
  let l:natural_widths = repeat([3], l:ncols)
  for l:r in range(0, len(l:rows) - 1)
    if l:r == 1
      continue
    endif
    for l:c in range(0, l:ncols - 1)
      let l:dw = strdisplaywidth(l:rows[l:r][l:c])
      if l:dw > l:natural_widths[l:c]
        let l:natural_widths[l:c] = l:dw
      endif
    endfor
  endfor

  return {
        \ 'start': a:start_lnum,
        \ 'end': a:end_lnum,
        \ 'raw_lines': l:raw_lines,
        \ 'indent': l:indent,
        \ 'rows': l:rows,
        \ 'ncols': l:ncols,
        \ 'aligns': l:aligns,
        \ 'natural_widths': l:natural_widths,
        \ }
endfunction

" ============================================================================
" Column budget calculation (water-filling algorithm)
" ============================================================================

function! s:GetMaxTableWidth() abort
  let l:cfg = get(g:, 'prose_markdown_table_max_width', 0)
  if l:cfg < 0
    return -1
  endif
  if l:cfg > 0
    return l:cfg
  endif
  let l:gutter = (&number || &relativenumber ? max([&numberwidth, len(string(line('$'))) + 1]) : 0) + &foldcolumn
  return max([20, winwidth(0) - l:gutter - 1])
endfunction

" Compute per-column display budgets: short columns keep natural width; remaining space is shared across wide columns
function! s:ComputeColBudgets(natural_widths, max_table_width, indent_width) abort
  let l:ncols = len(a:natural_widths)
  let l:budgets = copy(a:natural_widths)
  if a:max_table_width < 0 || l:ncols == 0
    return l:budgets
  endif

  " Pipe table overhead: indent + '|' + 3 chars per col (' ' + ' ' + '|')
  let l:overhead = a:indent_width + 3 * l:ncols + 1
  let l:avail = max([3 * l:ncols, a:max_table_width - l:overhead])

  let l:total_natural = 0
  for l:w in a:natural_widths
    let l:total_natural += l:w
  endfor
  if l:total_natural <= l:avail
    return l:budgets
  endif

  let l:fixed = repeat([0], l:ncols)
  let l:remaining = l:avail

  while 1
    let l:unfixed_idxs = []
    for l:c in range(0, l:ncols - 1)
      if !l:fixed[l:c]
        call add(l:unfixed_idxs, l:c)
      endif
    endfor

    if empty(l:unfixed_idxs)
      break
    endif

    let l:share = l:remaining / len(l:unfixed_idxs)
    let l:newly_fixed = 0

    for l:c in l:unfixed_idxs
      if a:natural_widths[l:c] <= l:share
        let l:fixed[l:c] = 1
        let l:budgets[l:c] = a:natural_widths[l:c]
        let l:remaining -= a:natural_widths[l:c]
        let l:newly_fixed = 1
      endif
    endfor

    if !l:newly_fixed
      let l:k = len(l:unfixed_idxs)
      let l:base = max([3, l:remaining / l:k])
      let l:extra = l:remaining - l:base * l:k
      for l:idx in range(0, l:k - 1)
        let l:c = l:unfixed_idxs[l:idx]
        let l:budgets[l:c] = l:base + (l:idx < l:extra ? 1 : 0)
      endfor
      break
    endif
  endwhile

  return l:budgets
endfunction

" ============================================================================
" Formatting: Aligned & Compact
" ============================================================================

function! s:FormatSepCell(align, width) abort
  let l:w = max([3, a:width])
  if a:align ==# 'center'
    return ':' . repeat('-', max([1, l:w - 2])) . ':'
  elseif a:align ==# 'right'
    return repeat('-', l:w - 1) . ':'
  elseif a:align ==# 'left_explicit'
    return ':' . repeat('-', l:w - 1)
  endif
  return repeat('-', l:w)
endfunction

function! s:PadCell(text, width, align) abort
  let l:dw = strdisplaywidth(a:text)
  if l:dw >= a:width
    return a:text
  endif
  let l:pad = a:width - l:dw
  if a:align ==# 'right'
    return repeat(' ', l:pad) . a:text
  elseif a:align ==# 'center'
    let l:left = l:pad / 2
    let l:right = l:pad - l:left
    return repeat(' ', l:left) . a:text . repeat(' ', l:right)
  endif
  return a:text . repeat(' ', l:pad)
endfunction

" Build aligned lines AND truncation descriptor list for overflowing cells
function! s:BuildAligned(tbl) abort
  let l:max_w = s:GetMaxTableWidth()
  let l:indent_w = strdisplaywidth(a:tbl.indent)
  let l:budgets = s:ComputeColBudgets(a:tbl.natural_widths, l:max_w, l:indent_w)

  let l:out_lines = []
  let l:truncs = []

  for l:r in range(0, len(a:tbl.rows) - 1)
    let l:lnum = a:tbl.start + l:r
    let l:line = a:tbl.indent . '|'

    for l:c in range(0, a:tbl.ncols - 1)
      let l:w = l:budgets[l:c]
      let l:align = a:tbl.aligns[l:c]
      if l:r == 1
        let l:formatted = s:FormatSepCell(l:align, l:w)
        let l:line .= ' ' . l:formatted . ' |'
      else
        let l:raw = a:tbl.rows[l:r][l:c]
        let l:dw = strdisplaywidth(l:raw)
        let l:cell_start = strlen(l:line) + 2 " 1-based byte index after '| '
        if l:dw > l:w
          let l:line .= ' ' . l:raw . ' |'
          call add(l:truncs, {
                \ 'lnum': l:lnum,
                \ 'col_idx': l:c,
                \ 'start_byte': l:cell_start,
                \ 'end_byte': l:cell_start + strlen(l:raw) - 1,
                \ 'budget': l:w,
                \ 'align': l:align,
                \ 'text': l:raw,
                \ 'header': a:tbl.rows[0][l:c],
                \ })
        else
          let l:line .= ' ' . s:PadCell(l:raw, l:w, l:align) . ' |'
        endif
      endif
    endfor

    call add(l:out_lines, l:line)
  endfor

  return {'lines': l:out_lines, 'truncs': l:truncs, 'budgets': l:budgets}
endfunction

" Build compact lines (ultra-compact '|a|b|' by default, or '| a | b |' if compact_spaces=1)
function! s:BuildCompact(tbl) abort
  let l:spaced = get(g:, 'prose_markdown_table_compact_spaces', 0)
  let l:sep_l = l:spaced ? ' ' : ''
  let l:sep_r = l:spaced ? ' ' : ''
  let l:out_lines = []

  for l:r in range(0, len(a:tbl.rows) - 1)
    let l:parts = []
    for l:c in range(0, a:tbl.ncols - 1)
      if l:r == 1
        let l:align = a:tbl.aligns[l:c]
        if l:align ==# 'center'
          call add(l:parts, ':---:')
        elseif l:align ==# 'right'
          call add(l:parts, '---:')
        elseif l:align ==# 'left_explicit'
          call add(l:parts, ':---')
        else
          call add(l:parts, '---')
        endif
      else
        call add(l:parts, a:tbl.rows[l:r][l:c])
      endif
    endfor
    call add(l:out_lines, a:tbl.indent . '|' . l:sep_l . join(l:parts, l:sep_r . '|' . l:sep_l) . l:sep_r . '|')
  endfor

  return l:out_lines
endfunction

" ============================================================================
" Cursor cell index & navigation helpers
" ============================================================================

function! s:GetCursorCellIndex(line, col_byte) abort
  let l:prefix = strpart(a:line, 0, max([0, a:col_byte - 1]))
  let l:prefix = substitute(l:prefix, '^\s*|', '', '')
  let l:idx = 0
  let l:in_code = 0
  let l:i = 0
  let l:n = strlen(l:prefix)
  while l:i < l:n
    let l:ch = l:prefix[l:i]
    if l:ch ==# '\' && l:i + 1 < l:n && l:prefix[l:i + 1] ==# '|'
      let l:i += 2
      continue
    elseif l:ch ==# '`'
      let l:in_code = !l:in_code
    elseif l:ch ==# '|' && !l:in_code
      let l:idx += 1
    endif
    let l:i += 1
  endwhile
  return l:idx
endfunction

function! s:FindCellStartByte(line, target_idx) abort
  let l:idx = 0
  let l:in_code = 0
  let l:lead = matchend(a:line, '^\s*|')
  if l:lead < 0
    return 1
  endif
  let l:i = l:lead
  let l:n = strlen(a:line)
  if a:target_idx == 0
    let l:ws = matchend(a:line, '^[ \t]*', l:i)
    return (l:ws >= 0 ? l:ws : l:i) + 1
  endif
  while l:i < l:n
    let l:ch = a:line[l:i]
    if l:ch ==# '\' && l:i + 1 < l:n && a:line[l:i + 1] ==# '|'
      let l:i += 2
      continue
    elseif l:ch ==# '`'
      let l:in_code = !l:in_code
    elseif l:ch ==# '|' && !l:in_code
      let l:idx += 1
      if l:idx == a:target_idx
        let l:ws = matchend(a:line, '^[ \t]*', l:i + 1)
        return (l:ws >= 0 ? l:ws : l:i + 1) + 1
      endif
    endif
    let l:i += 1
  endwhile
  return 1
endfunction

" Move cursor to the visible start of (lnum, cell_idx) and keep leftcol anchored at 0
function! s:MoveToCell(lnum, cell_idx) abort
  let l:col = s:FindCellStartByte(getline(a:lnum), a:cell_idx)

  " For right-aligned truncated cells, land on the first visible byte after the concealed prefix
  if exists('b:prose_md_table_truncs') && has_key(b:prose_md_table_truncs, a:lnum)
    for l:t in b:prose_md_table_truncs[a:lnum]
      if l:t.col_idx == a:cell_idx && has_key(l:t, 'visible_start_byte')
        let l:col = l:t.visible_start_byte
        break
      endif
    endfor
  endif

  call cursor(a:lnum, l:col)
  if !&l:wrap && winsaveview().leftcol > 0
    call winrestview({'leftcol': 0})
  endif
endfunction

" Navigate to next cell (direction = 1) or previous cell (direction = -1) inside a table
function! s:JumpCell(direction, key, fallback_keys) abort
  let l:lnum = line('.')
  if foldclosed(l:lnum) != -1
    call s:ReplaySavedMap(a:key, a:fallback_keys)
    return
  endif

  let [l:start, l:end] = s:FindTableBounds(l:lnum)
  if l:start == 0
    call s:ReplaySavedMap(a:key, a:fallback_keys)
    return
  endif

  call s:ClosePopup()

  let l:sep_lnum = l:start + 1
  let l:cells = s:SplitCells(getline(l:lnum))
  let l:ncols = max([1, len(l:cells)])
  let l:cur_idx = min([l:ncols - 1, s:GetCursorCellIndex(getline(l:lnum), col('.'))])

  if a:direction > 0
    if l:lnum == l:sep_lnum
      let l:next_lnum = (l:lnum < l:end) ? l:lnum + 1 : l:start
      call s:MoveToCell(l:next_lnum, 0)
      return
    endif
    if l:cur_idx + 1 < l:ncols
      call s:MoveToCell(l:lnum, l:cur_idx + 1)
    else
      let l:next_lnum = l:lnum + 1
      if l:next_lnum == l:sep_lnum
        let l:next_lnum += 1
      endif
      if l:next_lnum > l:end
        let l:next_lnum = l:start
      endif
      call s:MoveToCell(l:next_lnum, 0)
    endif
  else
    if l:lnum == l:sep_lnum
      let l:prev_cells = s:SplitCells(getline(l:start))
      call s:MoveToCell(l:start, max([0, len(l:prev_cells) - 1]))
      return
    endif
    if l:cur_idx > 0
      call s:MoveToCell(l:lnum, l:cur_idx - 1)
    else
      let l:prev_lnum = l:lnum - 1
      if l:prev_lnum == l:sep_lnum
        let l:prev_lnum -= 1
      endif
      if l:prev_lnum < l:start
        let l:prev_lnum = l:end
        if l:prev_lnum == l:sep_lnum
          let l:prev_lnum = l:start
        endif
      endif
      let l:prev_cells = s:SplitCells(getline(l:prev_lnum))
      call s:MoveToCell(l:prev_lnum, max([0, len(l:prev_cells) - 1]))
    endif
  endif
endfunction

function! prose_markdown#table#next_cell() abort
  let l:key = get(g:, 'prose_markdown_table_next_cell_key', '<Tab>')
  call s:JumpCell(1, l:key, "\<Tab>")
endfunction

function! prose_markdown#table#prev_cell() abort
  let l:key = get(g:, 'prose_markdown_table_prev_cell_key', '<S-Tab>')
  call s:JumpCell(-1, l:key, "\<S-Tab>")
endfunction

" ============================================================================
" Visual truncation overlays (Conceal + red virtual text triangle) & popup
" ============================================================================

function! s:ClosePopup() abort
  if exists('b:prose_md_table_popup_id') && b:prose_md_table_popup_id > 0
    if has('popupwin')
      silent! call popup_close(b:prose_md_table_popup_id)
    endif
    let b:prose_md_table_popup_id = 0
    let b:prose_md_table_popup_lnum = 0
    let b:prose_md_table_popup_cell = -1
  endif
endfunction

" Popup key filter: <Esc> dismisses popup immediately; all other keys pass through to Vim
function! s:PopupFilter(winid, key) abort
  if a:key ==# "\<Esc>"
    call s:ClosePopup()
    return 1
  endif
  return 0
endfunction

" Clear all visual truncation overlays (matches & text props) in current buffer/window
function! s:ClearOverlays() abort
  call s:ClosePopup()

  if exists('w:prose_md_table_match_ids')
    for l:mid in w:prose_md_table_match_ids
      silent! call matchdelete(l:mid)
    endfor
    let w:prose_md_table_match_ids = []
  endif

  if has('textprop') && !empty(prop_type_get('ProseMdTableTrunc'))
    silent! call prop_remove({'type': 'ProseMdTableTrunc', 'all': 1}, 1, line('$'))
  endif

  let b:prose_md_table_truncs = {}
  let w:prose_md_table_active_range = [0, 0]
  let w:prose_md_table_checked_range = [0, 0]

  if exists('w:prose_md_table_saved_conceal')
    let &l:conceallevel = w:prose_md_table_saved_conceal.level
    let &l:concealcursor = w:prose_md_table_saved_conceal.cursor
    unlet w:prose_md_table_saved_conceal
  endif

  if exists('w:prose_md_table_saved_wrap')
    let &l:wrap = w:prose_md_table_saved_wrap
    unlet w:prose_md_table_saved_wrap
  endif
endfunction

" Compute prefix of a:text whose display width <= a:target_dw
function! s:TakePrefixByWidth(text, target_dw) abort
  let l:nchars = strchars(a:text)
  let l:dw = 0
  let l:kept = ''
  for l:i in range(0, l:nchars - 1)
    let l:ch = strcharpart(a:text, l:i, 1)
    let l:cw = strdisplaywidth(l:ch)
    if l:dw + l:cw > a:target_dw
      break
    endif
    let l:kept .= l:ch
    let l:dw += l:cw
  endfor
  return [l:kept, l:dw]
endfunction

" Compute suffix of a:text whose display width <= a:target_dw
function! s:TakeSuffixByWidth(text, target_dw) abort
  let l:nchars = strchars(a:text)
  let l:dw = 0
  let l:kept = ''
  for l:i in range(l:nchars - 1, 0, -1)
    let l:ch = strcharpart(a:text, l:i, 1)
    let l:cw = strdisplaywidth(l:ch)
    if l:dw + l:cw > a:target_dw
      break
    endif
    let l:kept = l:ch . l:kept
    let l:dw += l:cw
  endfor
  return [l:kept, l:dw]
endfunction

" Apply conceal + virtual-text red triangle overlays for a list of truncation entries
function! s:ApplyOverlays(truncs) abort
  if empty(a:truncs) || !has('conceal')
    return
  endif

  call s:EnsureHighlightAndPropType()

  if !exists('w:prose_md_table_saved_conceal')
    let w:prose_md_table_saved_conceal = {
          \ 'level': &l:conceallevel,
          \ 'cursor': &l:concealcursor,
          \ }
  endif
  setlocal conceallevel=2 concealcursor=nc

  if !exists('w:prose_md_table_match_ids')
    let w:prose_md_table_match_ids = []
  endif
  if !exists('b:prose_md_table_truncs')
    let b:prose_md_table_truncs = {}
  endif

  let l:right_ch = get(g:, 'prose_markdown_table_truncate_right_char', '▸')
  let l:left_ch = get(g:, 'prose_markdown_table_truncate_left_char', '◂')
  let l:right_dw = max([1, strdisplaywidth(l:right_ch)])
  let l:left_dw = max([1, strdisplaywidth(l:left_ch)])
  let l:use_props = has('textprop')

  for l:t in a:truncs
    let l:lnum = l:t.lnum
    let l:entry = copy(l:t)
    let l:entry.visible_start_byte = l:t.start_byte

    if l:t.align ==# 'right'
      let l:target_dw = max([0, l:t.budget - l:left_dw])
      let [l:kept, l:kept_dw] = s:TakeSuffixByWidth(l:t.text, l:target_dw)
      let l:hidden_bytes = strlen(l:t.text) - strlen(l:kept)
      if l:hidden_bytes <= 0
        continue
      endif
      let l:entry.visible_start_byte = l:t.start_byte + l:hidden_bytes
      if l:use_props
        let l:mid = matchaddpos('Conceal', [[l:lnum, l:t.start_byte, l:hidden_bytes]], 10, -1, {'conceal': ''})
        if l:mid > 0
          call add(w:prose_md_table_match_ids, l:mid)
        endif
        let l:pad = repeat(' ', max([0, l:t.budget - l:kept_dw - l:left_dw]))
        call prop_add(l:lnum, l:t.start_byte, {'type': 'ProseMdTableTrunc', 'text': l:left_ch . l:pad})
      else
        let l:mid = matchaddpos('Conceal', [[l:lnum, l:t.start_byte, l:hidden_bytes]], 10, -1, {'conceal': l:left_ch})
        if l:mid > 0
          call add(w:prose_md_table_match_ids, l:mid)
        endif
      endif
    else
      let l:target_dw = max([0, l:t.budget - l:right_dw])
      let [l:kept, l:kept_dw] = s:TakePrefixByWidth(l:t.text, l:target_dw)
      let l:kept_bytes = strlen(l:kept)
      let l:hidden_bytes = strlen(l:t.text) - l:kept_bytes
      if l:hidden_bytes <= 0
        continue
      endif
      let l:hide_start = l:t.start_byte + l:kept_bytes
      if l:use_props
        let l:mid = matchaddpos('Conceal', [[l:lnum, l:hide_start, l:hidden_bytes]], 10, -1, {'conceal': ''})
        if l:mid > 0
          call add(w:prose_md_table_match_ids, l:mid)
        endif
        let l:pad = repeat(' ', max([0, l:t.budget - l:kept_dw - l:right_dw]))
        call prop_add(l:lnum, l:hide_start, {'type': 'ProseMdTableTrunc', 'text': l:pad . l:right_ch})
      else
        let l:mid = matchaddpos('Conceal', [[l:lnum, l:hide_start, l:hidden_bytes]], 10, -1, {'conceal': l:right_ch})
        if l:mid > 0
          call add(w:prose_md_table_match_ids, l:mid)
        endif
      endif
    endif

    if !has_key(b:prose_md_table_truncs, l:lnum)
      let b:prose_md_table_truncs[l:lnum] = []
    endif
    call add(b:prose_md_table_truncs[l:lnum], l:entry)
  endfor
endfunction

" Scan buffer for aligned tables that need visual truncation overlays.
function! prose_markdown#table#refresh_overlays() abort
  if &filetype !=# 'markdown' || !get(g:, 'prose_markdown_table_enabled', 1)
    return
  endif
  if mode() =~# '^[iR]'
    return
  endif

  call s:ClearOverlays()

  let l:gutter = (&number || &relativenumber ? max([&numberwidth, len(string(line('$'))) + 1]) : 0) + &foldcolumn
  let l:win_avail = max([1, winwidth(0) - l:gutter])
  let l:cur_lnum = line('.')
  let l:cur_folded = (foldclosed(l:cur_lnum) != -1)
  let l:auto_nowrap = get(g:, 'prose_markdown_table_auto_nowrap', 1)
  let l:need_nowrap = 0
  let l:active_range = [0, 0]
  let l:checked_range = [0, 0]

  let l:all_truncs = []
  let l:total = line('$')
  let l:lnum = 1
  while l:lnum <= l:total
    if s:IsTableLine(getline(l:lnum))
      let [l:start, l:end] = s:FindTableBounds(l:lnum)
      if l:start > 0
        let l:cursor_in_table = (!l:cur_folded && l:cur_lnum >= l:start && l:cur_lnum <= l:end)
        if l:cursor_in_table
          let l:checked_range = [l:start, l:end]
        endif
        let l:tbl = s:ParseTable(l:start, l:end)
        let l:aligned = s:BuildAligned(l:tbl)
        if l:tbl.raw_lines ==# l:aligned.lines && !empty(l:aligned.truncs)
          let l:raw_exceeds_win = 0
          for l:rl in l:tbl.raw_lines
            if strdisplaywidth(l:rl) > l:win_avail
              let l:raw_exceeds_win = 1
              break
            endif
          endfor

          if !l:raw_exceeds_win || !&l:wrap
            call extend(l:all_truncs, l:aligned.truncs)
          elseif l:auto_nowrap && l:cursor_in_table
            let l:need_nowrap = 1
            let l:active_range = [l:start, l:end]
            call extend(l:all_truncs, l:aligned.truncs)
          endif
        endif
        let l:lnum = l:end + 1
        continue
      endif
    endif
    let l:lnum += 1
  endwhile

  let w:prose_md_table_checked_range = l:checked_range
  if l:need_nowrap
    if !exists('w:prose_md_table_saved_wrap')
      let w:prose_md_table_saved_wrap = &l:wrap
    endif
    setlocal nowrap
    let w:prose_md_table_active_range = l:active_range
    if winsaveview().leftcol > 0
      call winrestview({'leftcol': 0})
    endif
  else
    let w:prose_md_table_active_range = [0, 0]
  endif

  if !empty(l:all_truncs)
    call s:ApplyOverlays(l:all_truncs)
  endif
endfunction

" Toggle floating popup showing full text of the current table cell (<Leader>c)
function! prose_markdown#table#cell_toggle() abort
  let l:lnum = line('.')
  let l:key = get(g:, 'prose_markdown_table_cell_key', '<Leader>c')

  if foldclosed(l:lnum) != -1
    call s:ClosePopup()
    call s:ReplaySavedMap(l:key, '')
    return
  endif

  let [l:start, l:end] = s:FindTableBounds(l:lnum)
  if l:start == 0
    call s:ClosePopup()
    call s:ReplaySavedMap(l:key, '')
    return
  endif

  if !has('popupwin')
    return
  endif

  let l:cell_idx = s:GetCursorCellIndex(getline(l:lnum), col('.'))

  " Toggle off if popup is already open on this exact cell
  if get(b:, 'prose_md_table_popup_id', 0) > 0
        \ && get(b:, 'prose_md_table_popup_lnum', 0) == l:lnum
        \ && get(b:, 'prose_md_table_popup_cell', -1) == l:cell_idx
    call s:ClosePopup()
    return
  endif

  call s:ClosePopup()

  let l:cells = s:SplitCells(getline(l:lnum))
  let l:text = get(l:cells, l:cell_idx, '')
  if empty(l:text)
    return
  endif

  let l:headers = s:SplitCells(getline(l:start))
  let l:header = get(l:headers, l:cell_idx, '')

  let l:win_top = win_screenpos(0)[0]
  let l:win_left = win_screenpos(0)[1]
  let l:lw = winwidth(0)
  let l:win_bot = l:win_top + winheight(0) - 1

  " Popup outer width budget: lp_max = max(20, min(0.66 * lw, 60))
  let l:lp_max = max([20, min([(2 * l:lw) / 3, 60])])
  let l:max_inner = max([1, l:lp_max - 4])
  let l:title = (!empty(l:header) && l:lnum > l:start) ? (' ' . l:header . ' ') : ''
  let l:inner_w = min([l:max_inner, max([strdisplaywidth(l:text), strdisplaywidth(l:title)])])
  " Outer popup width = inner text + 2 horizontal padding + 2 border columns
  let l:lp = l:inner_w + 4

  " True visual cursor column on screen (accounting for Conceal/leftcol when invoked via <Cmd>)
  if mode() !=# 'c' && screenrow() >= l:win_top && screenrow() <= l:win_bot
    let l:cur_scol = screencol()
  else
    let l:spos = screenpos(win_getid(), l:lnum, col('.'))
    let l:cur_scol = (type(l:spos) == v:t_dict && get(l:spos, 'col', 0) > 0) ? l:spos.col : l:win_left
  endif

  " Horizontal cursor position inside window (1-based) and popup left column xp
  let l:xc = l:cur_scol - l:win_left + 1
  let l:xp = l:xc - (l:lp / 2)
  if l:xp < 2
    let l:xp = 2
  elseif l:xp + l:lp > l:lw - 2
    let l:xp = l:lw - 2 - l:lp
  endif
  let l:popup_col = max([1, l:win_left + l:xp - 1])

  let l:opts = {
        \ 'line': 'cursor+1',
        \ 'col': l:popup_col,
        \ 'pos': 'topleft',
        \ 'flip': 1,
        \ 'wrap': 1,
        \ 'maxwidth': l:max_inner,
        \ 'border': [],
        \ 'borderchars': ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
        \ 'padding': [0, 1, 0, 1],
        \ 'zindex': 50,
        \ 'filter': function('s:PopupFilter'),
        \ }
  if !empty(l:title)
    let l:opts.title = l:title
  endif

  let b:prose_md_table_popup_id = popup_create(l:text, l:opts)
  call setwinvar(b:prose_md_table_popup_id, '&linebreak', 1)
  let b:prose_md_table_popup_lnum = l:lnum
  let b:prose_md_table_popup_cell = l:cell_idx
endfunction

" Lightweight O(1) CursorMoved handler:
" 1. Closes open cell popup when cursor leaves its cell
" 2. Keeps leftcol anchored at 0 inside a truncated nowrap table (no horizontal drift)
" 3. Toggles auto-nowrap only when crossing into or out of a wide aligned table
function! prose_markdown#table#on_cursor_moved() abort
  let l:lnum = line('.')
  let l:folded = (foldclosed(l:lnum) != -1)

  " 1. Close popup automatically if cursor left the popup's cell
  if get(b:, 'prose_md_table_popup_id', 0) > 0
    if l:folded || l:lnum != get(b:, 'prose_md_table_popup_lnum', 0)
          \ || s:GetCursorCellIndex(getline(l:lnum), col('.')) != get(b:, 'prose_md_table_popup_cell', -1)
      call s:ClosePopup()
    endif
  endif

  " 2. Boundary check for auto-nowrap (O(1) inside any already-checked table)
  let l:active = get(w:, 'prose_md_table_active_range', [0, 0])
  let l:checked = get(w:, 'prose_md_table_checked_range', [0, 0])
  if l:active[0] > 0
    if l:folded || l:lnum < l:active[0] || l:lnum > l:active[1]
      call prose_markdown#table#refresh_overlays()
    endif
  elseif l:checked[0] > 0 && !l:folded && l:lnum >= l:checked[0] && l:lnum <= l:checked[1]
    " Still inside an already-checked non-wide/compact table -> nothing to recompute
    return
  elseif !l:folded && s:IsTableLine(getline(l:lnum))
    if get(g:, 'prose_markdown_table_auto_nowrap', 1)
      call prose_markdown#table#refresh_overlays()
    endif
  elseif l:checked[0] > 0
    let w:prose_md_table_checked_range = [0, 0]
  endif
endfunction

" Optional mouse hover balloon expression (when 'balloonevalterm' or 'ballooneval' is active)
function! prose_markdown#table#balloon_expr() abort
  if !exists('b:prose_md_table_truncs') || !has_key(b:prose_md_table_truncs, v:beval_lnum)
    return ''
  endif
  for l:t in b:prose_md_table_truncs[v:beval_lnum]
    if v:beval_col >= l:t.start_byte && v:beval_col <= l:t.end_byte
      return l:t.text
    endif
  endfor
  return ''
endfunction

" Temporarily hide truncation overlays while in Insert mode for clean raw editing
function! prose_markdown#table#on_insert_enter() abort
  if exists('b:prose_md_table_truncs') && !empty(b:prose_md_table_truncs)
    let b:prose_md_table_had_overlays = 1
    call s:ClearOverlays()
  else
    call s:ClosePopup()
  endif
endfunction

function! prose_markdown#table#on_insert_leave() abort
  if get(b:, 'prose_md_table_had_overlays', 0)
    let b:prose_md_table_had_overlays = 0
    call prose_markdown#table#refresh_overlays()
  endif
endfunction

" ============================================================================
" Public commands: Align, Compact, Toggle
" ============================================================================

" Warn once per buffer if a known slow third-party syntax rule (markdownTableHeader) is active
function! s:WarnSlowTableSyntaxOnce() abort
  if get(b:, 'prose_md_table_slow_syntax_warned', 0)
    return
  endif
  let l:syn = ''
  silent! let l:syn = execute('syntax list markdownTableHeader')
  if l:syn =~# 'markdownTableHeader\s\+xxx'
    let b:prose_md_table_slow_syntax_warned = 1
    echohl WarningMsg
    if get(g:, 'prose_markdown_lang', 'en') ==# 'fr'
      echomsg '[vim-prose-markdown] Attention : la règle syntaxique tierce "markdownTableHeader" peut fortement ralentir les tableaux alignés.'
    else
      echomsg '[vim-prose-markdown] Warning: third-party syntax rule "markdownTableHeader" may severely slow down aligned tables.'
    endif
    echohl None
  endif
endfunction

function! s:ApplyTableLines(start_lnum, new_lines, cur_lnum, cur_cell_idx) abort
  call setline(a:start_lnum, a:new_lines)
  call prose_markdown#table#refresh_overlays()
  call s:MoveToCell(a:cur_lnum, a:cur_cell_idx)
endfunction

function! prose_markdown#table#align() abort
  let [l:start, l:end] = s:FindTableBounds(line('.'))
  if l:start == 0
    return
  endif

  let l:cur_lnum = line('.')
  let l:cur_cell_idx = s:GetCursorCellIndex(getline(l:cur_lnum), col('.'))
  let l:tbl = s:ParseTable(l:start, l:end)
  let l:aligned = s:BuildAligned(l:tbl)

  call s:ApplyTableLines(l:start, l:aligned.lines, l:cur_lnum, l:cur_cell_idx)
  call s:WarnSlowTableSyntaxOnce()
endfunction

function! prose_markdown#table#compact() abort
  let [l:start, l:end] = s:FindTableBounds(line('.'))
  if l:start == 0
    return
  endif

  let l:cur_lnum = line('.')
  let l:cur_cell_idx = s:GetCursorCellIndex(getline(l:cur_lnum), col('.'))
  let l:tbl = s:ParseTable(l:start, l:end)
  let l:compact = s:BuildCompact(l:tbl)

  call s:ApplyTableLines(l:start, l:compact, l:cur_lnum, l:cur_cell_idx)
endfunction

function! prose_markdown#table#toggle() abort
  let [l:start, l:end] = s:FindTableBounds(line('.'))
  if l:start == 0
    return
  endif

  let l:cur_lnum = line('.')
  let l:cur_cell_idx = s:GetCursorCellIndex(getline(l:cur_lnum), col('.'))
  let l:tbl = s:ParseTable(l:start, l:end)
  let l:aligned = s:BuildAligned(l:tbl)

  if l:tbl.raw_lines ==# l:aligned.lines
    let l:compact = s:BuildCompact(l:tbl)
    call s:ApplyTableLines(l:start, l:compact, l:cur_lnum, l:cur_cell_idx)
  else
    call s:ApplyTableLines(l:start, l:aligned.lines, l:cur_lnum, l:cur_cell_idx)
    call s:WarnSlowTableSyntaxOnce()
  endif
endfunction

" ============================================================================
" Optional lightweight O(n) syntax highlighting for Markdown pipe tables
" ============================================================================
function! prose_markdown#table#setup_syntax() abort
  if !get(g:, 'prose_markdown_table_syntax_enabled', 0) || !exists('g:syntax_on')
    return
  endif

  " Strictly anchored O(n) rules: zero catastrophic backtracking
  syntax match ProseMarkdownTableRow /^\s*|.*|\s*$/ contains=ProseMarkdownTablePipe,@markdownInline,@Spell
  syntax match ProseMarkdownTableHeader /^\s*|.*|\s*\ze\n\s*|\%(\s*:\?-\+:\?\s*|\)\+\s*$/ contains=ProseMarkdownTablePipe,@markdownInline,@Spell
  syntax match ProseMarkdownTablePipe /\%(\\\)\@<!|/ contained
  syntax match ProseMarkdownTableSeparator /^\s*|\%(\s*:\?-\+:\?\s*|\)\+\s*$/ contains=ProseMarkdownTablePipe,ProseMarkdownTableAlign
  syntax match ProseMarkdownTableAlign /:/ contained

  highlight default ProseMarkdownTableHeader term=bold cterm=bold gui=bold
  highlight default link ProseMarkdownTablePipe Delimiter
  highlight default link ProseMarkdownTableSeparator Comment
  highlight default link ProseMarkdownTableAlign Special
endfunction

" ============================================================================
" Buffer-local setup called from ftplugin/markdown.vim
" ============================================================================
function! prose_markdown#table#setup_buffer() abort
  call s:EnsureHighlightAndPropType()
  call prose_markdown#table#setup_syntax()

  command! -buffer MdTableToggle     call prose_markdown#table#toggle()
  command! -buffer MdTableAlign      call prose_markdown#table#align()
  command! -buffer MdTableCompact    call prose_markdown#table#compact()
  command! -buffer MdTableCellToggle call prose_markdown#table#cell_toggle()
  command! -buffer MdTableNextCell   call prose_markdown#table#next_cell()
  command! -buffer MdTablePrevCell   call prose_markdown#table#prev_cell()

  let l:cmd = has('patch-8.2.1978') ? '<Cmd>' : ':'

  let l:toggle_key = get(g:, 'prose_markdown_table_toggle_key', '<Leader>t')
  if !empty(l:toggle_key)
    execute 'nnoremap <buffer> <silent> ' . l:toggle_key . ' ' . l:cmd . 'MdTableToggle<CR>'
  endif

  let l:cell_key = get(g:, 'prose_markdown_table_cell_key', '<Leader>c')
  if !empty(l:cell_key)
    call s:SaveExistingMap(l:cell_key)
    execute 'nnoremap <buffer> <silent> ' . l:cell_key . ' ' . l:cmd . 'MdTableCellToggle<CR>'
  endif

  let l:next_key = get(g:, 'prose_markdown_table_next_cell_key', '<Tab>')
  if !empty(l:next_key)
    call s:SaveExistingMap(l:next_key)
    execute 'nnoremap <buffer> <silent> ' . l:next_key . ' ' . l:cmd . 'MdTableNextCell<CR>'
  endif

  let l:prev_key = get(g:, 'prose_markdown_table_prev_cell_key', '<S-Tab>')
  if !empty(l:prev_key)
    call s:SaveExistingMap(l:prev_key)
    execute 'nnoremap <buffer> <silent> ' . l:prev_key . ' ' . l:cmd . 'MdTablePrevCell<CR>'
  endif

  if has('balloon_eval') || has('balloon_eval_term')
    setlocal balloonexpr=prose_markdown#table#balloon_expr()
  endif

  augroup ProseMarkdownTables
    autocmd! * <buffer>
    autocmd Syntax <buffer> call prose_markdown#table#setup_syntax()
    autocmd BufWinEnter,WinEnter,VimResized <buffer> call prose_markdown#table#refresh_overlays()
    autocmd CursorMoved <buffer> call prose_markdown#table#on_cursor_moved()
    autocmd InsertEnter <buffer> call prose_markdown#table#on_insert_enter()
    autocmd InsertLeave <buffer> call prose_markdown#table#on_insert_leave()
    autocmd BufLeave,WinLeave <buffer> call <SID>ClearOverlays()
  augroup END

  call prose_markdown#table#refresh_overlays()
endfunction
