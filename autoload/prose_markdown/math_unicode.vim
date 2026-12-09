" vim-prose-markdown - Predictive Unicode math input mode for light prose
" Location: autoload/prose_markdown/math_unicode.vim
" License: MIT

" ============================================================================
" Default symbol dictionary
" Format: [trigger, unicode_symbol, category_label, tight_left]
" - tight_left = 1: strips a single preceding space after a left operand
"   (e.g. 'x ' + 'dans' -> 'x∈', 'ε ' + 'positif' -> 'ε>0').
" - tight_left = 0: preserves preceding whitespace (e.g. ', ' + 'pour tout' -> ', ∀').
" Single uppercase letters (R, Z, N, Q, C, P, K) trigger on 1 character.
" All other triggers activate starting at 2 characters.
" ============================================================================
let s:default_symbols = [
      \ ['pour tout',           '∀',  '[logic]',  0],
      \ ['quel que soit',       '∀',  '[logic]',  0],
      \ ['il existe',           '∃',  '[logic]',  0],
      \ ['il existe un unique', '∃!', '[logic]',  0],
      \ ["il n'existe pas",     '∄',  '[logic]',  0],
      \ ['tel que',             ':',  '[logic]',  0],
      \ ['non',                 '¬',  '[logic]',  0],
      \ ['negation',            '¬',  '[logic]',  0],
      \ ['et',                  '∧',  '[logic]',  0],
      \ ['ou',                  '∨',  '[logic]',  0],
      \ ['implique',            '⇒',  '[logic]',  0],
      \ ['reciproque',          '⇐',  '[logic]',  0],
      \ ['equivalent a',        '⇔',  '[logic]',  0],
      \ ['ssi',                 '⇔',  '[logic]',  0],
      \ ['tend vers',           '→',  '[arrow]',  1],
      \ ['fleche',              '→',  '[arrow]',  1],
      \ ['associe',             '↦',  '[arrow]',  1],
      \ ['envoie sur',          '↦',  '[arrow]',  1],
      \ ['dans',                '∈',  '[set]',    1],
      \ ['in',                  '∈',  '[set]',    1],
      \ ['appartient',          '∈',  '[set]',    1],
      \ ['appartenant a',       '∈',  '[set]',    1],
      \ ["n'appartient pas",    '∉',  '[set]',    1],
      \ ['non appartenant',     '∉',  '[set]',    1],
      \ ['inclus',              '⊂',  '[set]',    1],
      \ ['inclus ou egal',      '⊆',  '[set]',    1],
      \ ['non inclus',          '⊄',  '[set]',    1],
      \ ['union',               '∪',  '[set]',    1],
      \ ['inter',               '∩',  '[set]',    1],
      \ ['intersection',        '∩',  '[set]',    1],
      \ ['prive de',            '∖',  '[set]',    1],
      \ ['vide',                '∅',  '[set]',    0],
      \ ['ensemble vide',       '∅',  '[set]',    0],
      \ ['N',                   'ℕ',  '[set]',    0],
      \ ['naturels',            'ℕ',  '[set]',    0],
      \ ['Z',                   'ℤ',  '[set]',    0],
      \ ['entiers',             'ℤ',  '[set]',    0],
      \ ['Q',                   'ℚ',  '[set]',    0],
      \ ['rationnels',          'ℚ',  '[set]',    0],
      \ ['R',                   'ℝ',  '[set]',    0],
      \ ['reels',               'ℝ',  '[set]',    0],
      \ ['C',                   'ℂ',  '[set]',    0],
      \ ['complexes',           'ℂ',  '[set]',    0],
      \ ['P',                   'ℙ',  '[set]',    0],
      \ ['premiers',            'ℙ',  '[set]',    0],
      \ ['proba',               'ℙ',  '[set]',    0],
      \ ['K',                   '𝕂',  '[set]',    0],
      \ ['corps',               '𝕂',  '[set]',    0],
      \ ['fois',                '×',  '[op]',     1],
      \ ['produit',             '×',  '[op]',     1],
      \ ['croix',               '×',  '[op]',     1],
      \ ['point',               '⋅',  '[op]',     1],
      \ ['scalaire',            '⋅',  '[op]',     1],
      \ ['point median',        '·',  '[op]',     1],
      \ ['etoile',              '∗',  '[op]',     1],
      \ ['convolution',         '∗',  '[op]',     1],
      \ ['rond',                '∘',  '[op]',     1],
      \ ['compose',             '∘',  '[op]',     1],
      \ ['tenseur',             '⊗',  '[op]',     1],
      \ ['somme directe',       '⊕',  '[op]',     1],
      \ ['plus ou moins',       '±',  '[op]',     1],
      \ ['moins ou plus',       '∓',  '[op]',     1],
      \ ['divise par',          '÷',  '[op]',     1],
      \ ['divise',              '∣',  '[op]',     1],
      \ ['ne divise pas',       '∤',  '[op]',     1],
      \ ['positif',             '>0', '[rel]',    1],
      \ ['strictement positif', '>0', '[rel]',    1],
      \ ['positif ou nul',      '≥0', '[rel]',    1],
      \ ['negatif',             '<0', '[rel]',    1],
      \ ['strictement negatif', '<0', '[rel]',    1],
      \ ['negatif ou nul',      '≤0', '[rel]',    1],
      \ ['different',           '≠',  '[rel]',    1],
      \ ['inferieur ou egal',   '≤',  '[rel]',    1],
      \ ['superieur ou egal',   '≥',  '[rel]',    1],
      \ ['tres inferieur',      '≪',  '[rel]',    1],
      \ ['tres superieur',      '≫',  '[rel]',    1],
      \ ['environ',             '≈',  '[rel]',    1],
      \ ['asymptotique',        '≃',  '[rel]',    1],
      \ ['equivalent',          '∼',  '[rel]',    1],
      \ ['congru',              '≡',  '[rel]',    1],
      \ ['identique',           '≡',  '[rel]',    1],
      \ ['proportionnel',       '∝',  '[rel]',    1],
      \ ['defini par',          '≔',  '[rel]',    1],
      \ ['perpendiculaire',     '⊥',  '[geom]',   1],
      \ ['orthogonal',          '⊥',  '[geom]',   1],
      \ ['parallele',           '∥',  '[geom]',   1],
      \ ['angle',               '∠',  '[geom]',   0],
      \ ['degre',               '°',  '[geom]',   1],
      \ ['integrale',           '∫',  '[calc]',   0],
      \ ['integrale double',    '∬',  '[calc]',   0],
      \ ['integrale triple',    '∭',  '[calc]',   0],
      \ ['integrale fermee',    '∮',  '[calc]',   0],
      \ ['contour',             '∮',  '[calc]',   0],
      \ ['d rond',              '∂',  '[calc]',   0],
      \ ['derivee partielle',   '∂',  '[calc]',   0],
      \ ['nabla',               '∇',  '[calc]',   0],
      \ ['grad',                '∇',  '[calc]',   0],
      \ ['gradient',            '∇',  '[calc]',   0],
      \ ['div',                 '∇⋅', '[calc]',   0],
      \ ['divergence',          '∇⋅', '[calc]',   0],
      \ ['rot',                 '∇∧', '[calc]',   0],
      \ ['rotationnel',         '∇∧', '[calc]',   0],
      \ ['rot x',               '∇×', '[calc]',   0],
      \ ['curl',                '∇×', '[calc]',   0],
      \ ['laplacien',           '∆',  '[calc]',   0],
      \ ['laplacien nabla',     '∇²', '[calc]',   0],
      \ ['dalembertien',        '□',  '[calc]',   0],
      \ ['box',                 '□',  '[calc]',   0],
      \ ['prime',               '′',  '[calc]',   1],
      \ ['seconde',             '″',  '[calc]',   1],
      \ ['racine',              '√',  '[calc]',   0],
      \ ['racine cubique',      '∛',  '[calc]',   0],
      \ ['racine quatrieme',    '∜',  '[calc]',   0],
      \ ['somme',               '∑',  '[calc]',   0],
      \ ['produit grand',       '∏',  '[calc]',   0],
      \ ['infini',              '∞',  '[calc]',   0],
      \ ['alpha',               'α',  '[greek]',  0],
      \ ['beta',                'β',  '[greek]',  0],
      \ ['gamma',               'γ',  '[greek]',  0],
      \ ['delta',               'δ',  '[greek]',  0],
      \ ['epsilon',             'ε',  '[greek]',  0],
      \ ['varepsilon',          'ϵ',  '[greek]',  0],
      \ ['zeta',                'ζ',  '[greek]',  0],
      \ ['eta',                 'η',  '[greek]',  0],
      \ ['theta',               'θ',  '[greek]',  0],
      \ ['vartheta',            'ϑ',  '[greek]',  0],
      \ ['iota',                'ι',  '[greek]',  0],
      \ ['kappa',               'κ',  '[greek]',  0],
      \ ['lambda',              'λ',  '[greek]',  0],
      \ ['mu',                  'μ',  '[greek]',  0],
      \ ['nu',                  'ν',  '[greek]',  0],
      \ ['xi',                  'ξ',  '[greek]',  0],
      \ ['omicron',             'ο',  '[greek]',  0],
      \ ['pi',                  'π',  '[greek]',  0],
      \ ['rho',                 'ρ',  '[greek]',  0],
      \ ['sigma',               'σ',  '[greek]',  0],
      \ ['varsigma',            'ς',  '[greek]',  0],
      \ ['tau',                 'τ',  '[greek]',  0],
      \ ['upsilon',             'υ',  '[greek]',  0],
      \ ['phi',                 'φ',  '[greek]',  0],
      \ ['varphi',              'ϕ',  '[greek]',  0],
      \ ['chi',                 'χ',  '[greek]',  0],
      \ ['psi',                 'ψ',  '[greek]',  0],
      \ ['omega',               'ω',  '[greek]',  0],
      \ ['Alpha',               'Α',  '[GREEK]',  0],
      \ ['Beta',                'Β',  '[GREEK]',  0],
      \ ['Gamma',               'Γ',  '[GREEK]',  0],
      \ ['Delta',               'Δ',  '[GREEK]',  0],
      \ ['Epsilon',             'Ε',  '[GREEK]',  0],
      \ ['Zeta',                'Ζ',  '[GREEK]',  0],
      \ ['Eta',                 'Η',  '[GREEK]',  0],
      \ ['Theta',               'Θ',  '[GREEK]',  0],
      \ ['Iota',                'Ι',  '[GREEK]',  0],
      \ ['Kappa',               'Κ',  '[GREEK]',  0],
      \ ['Lambda',              'Λ',  '[GREEK]',  0],
      \ ['Mu',                  'Μ',  '[GREEK]',  0],
      \ ['Nu',                  'Ν',  '[GREEK]',  0],
      \ ['Xi',                  'Ξ',  '[GREEK]',  0],
      \ ['Omicron',             'Ο',  '[GREEK]',  0],
      \ ['Pi',                  'Π',  '[GREEK]',  0],
      \ ['Rho',                 'Ρ',  '[GREEK]',  0],
      \ ['Sigma',               'Σ',  '[GREEK]',  0],
      \ ['Tau',                 'Τ',  '[GREEK]',  0],
      \ ['Upsilon',             'Υ',  '[GREEK]',  0],
      \ ['Phi',                 'Φ',  '[GREEK]',  0],
      \ ['Chi',                 'Χ',  '[GREEK]',  0],
      \ ['Psi',                 'Ψ',  '[GREEK]',  0],
      \ ['Omega',               'Ω',  '[GREEK]',  0],
      \ ['aleph',               'ℵ',  '[hebrew]', 0],
      \ ['beth',                'ℶ',  '[hebrew]', 0],
      \ ['gimel',               'ℷ',  '[hebrew]', 0],
      \ ['daleth',              'ℸ',  '[hebrew]', 0],
      \ ['cqfd',                '∎',  '[misc]',   0],
      \ ['points',              '…',  '[misc]',   0],
      \ ['suspension',          '…',  '[misc]',   0],
      \ ['points milieu',       '⋯',  '[misc]',   0],
      \ ['l rond',              'ℓ',  '[misc]',   0],
      \ ['h barre',             'ℏ',  '[misc]',   0],
      \ ]

" Normalize French diacritics so accented and unaccented input both match
function! s:Normalize(str) abort
  return tr(a:str,
        \ 'éèêëàâäùûüîïôöçÉÈÊËÀÂÄÙÛÜÎÏÔÖÇ',
        \ 'eeeeaaauuuiioocEEEEAAAUUUIIOOC')
endfunction

" Build merged symbol list combining defaults with g:prose_markdown_math_symbols
function! prose_markdown#math_unicode#get_symbols() abort
  let l:overrides = get(g:, 'prose_markdown_math_symbols', {})
  let l:entries = []
  let l:seen = {}

  for l:item in s:default_symbols
    let l:trig = l:item[0]
    let l:def_tight = get(l:item, 3, 0)
    if has_key(l:overrides, l:trig)
      let l:seen[l:trig] = 1
      let l:ov = l:overrides[l:trig]
      " Setting a trigger to an empty string disables it
      if type(l:ov) == v:t_string
        if !empty(l:ov)
          call add(l:entries, [l:trig, l:ov, l:item[2], l:def_tight])
        endif
      elseif type(l:ov) == v:t_dict && !empty(get(l:ov, 'word', ''))
        call add(l:entries, [
              \ l:trig,
              \ l:ov.word,
              \ get(l:ov, 'menu', l:item[2]),
              \ get(l:ov, 'tight_left', l:def_tight),
              \ ])
      endif
    else
      call add(l:entries, l:item)
    endif
  endfor

  " Append user-defined triggers not present in defaults
  for [l:trig, l:val] in items(l:overrides)
    if has_key(l:seen, l:trig)
      continue
    endif
    if type(l:val) == v:t_string && !empty(l:val)
      call add(l:entries, [l:trig, l:val, '[custom]', 0])
    elseif type(l:val) == v:t_dict && !empty(get(l:val, 'word', ''))
      call add(l:entries, [
            \ l:trig,
            \ l:val.word,
            \ get(l:val, 'menu', '[custom]'),
            \ get(l:val, 'tight_left', 0),
            \ ])
    endif
  endfor

  return l:entries
endfunction

" Find matching completion entries for a given typed prefix
function! s:FindMatches(prefix, symbols) abort
  let l:norm = s:Normalize(a:prefix)
  let l:len = strlen(l:norm)
  let l:is_single_upper = (l:len == 1 && l:norm =~# '^[A-Z]$')
  let l:matches = []

  if l:len == 0
    return l:matches
  endif

  " Single lowercase character never triggers popup (keeps variables x, y, n clean)
  if l:len == 1 && !l:is_single_upper
    return l:matches
  endif

  for l:item in a:symbols
    let l:trig = l:item[0]
    let l:norm_trig = s:Normalize(l:trig)

    if l:is_single_upper
      " Single uppercase letter only matches exact 1-letter triggers (R, Z, N, ...)
      let l:ok = (l:norm_trig ==# l:norm)
    else
      " Case-sensitive prefix match so 'sigma' -> σ and 'Sigma' -> Σ
      let l:ok = (stridx(l:norm_trig, l:norm) == 0)
    endif

    if l:ok
      call add(l:matches, {
            \ 'word': l:item[1],
            \ 'abbr': l:item[1] . '  ' . l:trig,
            \ 'menu': l:item[2],
            \ 'user_data': get(l:item, 3, 0) ? 'tight_left' : '',
            \ 'icase': 0,
            \ 'dup': 1,
            \ })
    endif
  endfor

  return l:matches
endfunction

" Extract candidate prefixes (longest multi-word phrase first, down to current word)
function! s:FindBestCompletion() abort
  let l:col = col('.') - 1
  if l:col <= 0
    return [-1, []]
  endif

  let l:before = strpart(getline('.'), 0, l:col)
  " Extract trailing sequence of letters, apostrophes, and spaces
  let l:span = matchstr(l:before, "[A-Za-zÀ-ÿ' ]\\+$")
  if empty(l:span) || l:span =~# '\s$'
    return [-1, []]
  endif

  let l:span_start = l:col - strlen(l:span)
  let l:symbols = get(b:, 'prose_markdown_math_cache', [])
  if empty(l:symbols)
    let l:symbols = prose_markdown#math_unicode#get_symbols()
    let b:prose_markdown_math_cache = l:symbols
  endif

  " Collect byte offsets of word starts inside l:span (leftmost = longest phrase first)
  let l:starts = []
  let l:idx = 0
  let l:span_len = strlen(l:span)
  while l:idx < l:span_len
    if l:span[l:idx] !=# ' ' && (l:idx == 0 || l:span[l:idx - 1] ==# ' ')
      call add(l:starts, l:idx)
    endif
    let l:idx += 1
  endwhile

  " Limit lookback to the last 4 words to avoid scanning whole sentences
  if len(l:starts) > 4
    let l:starts = l:starts[-4:]
  endif

  for l:off in l:starts
    let l:prefix = strpart(l:span, l:off)
    let l:matches = s:FindMatches(l:prefix, l:symbols)
    if !empty(l:matches)
      return [l:span_start + l:off + 1, l:matches]
    endif
  endfor

  return [-1, []]
endfunction

" Triggered on TextChangedI / TextChangedP while math mode is active
function! s:OnTextChanged() abort
  if !get(b:, 'prose_markdown_math_mode', 0) || mode() !=# 'i'
    return
  endif

  " Do not re-filter or close the popup while navigating candidates (<Tab>/<Down>)
  if pumvisible() && complete_info(['selected']).selected != -1
    return
  endif

  let [l:startcol, l:matches] = s:FindBestCompletion()
  if l:startcol > 0 && !empty(l:matches)
    call complete(l:startcol, l:matches)
  elseif pumvisible()
    " Close popup cleanly if typed characters no longer match any trigger
    call complete(col('.'), [])
  endif
endfunction

" Strip single separating space after a left operand for binary/postfix symbols
function! s:OnCompleteDone() abort
  if !get(b:, 'prose_markdown_math_mode', 0) || mode() !=# 'i'
    return
  endif

  let l:item = get(v:, 'completed_item', {})
  if empty(l:item) || get(l:item, 'user_data', '') !=# 'tight_left'
    return
  endif

  let l:word = get(l:item, 'word', '')
  if empty(l:word)
    return
  endif

  let l:line = getline('.')
  let l:col = col('.') - 1
  let l:before = strpart(l:line, 0, l:col)
  let l:after = strpart(l:line, l:col)

  let l:pat = '\m\(\S\)\s\(\V' . escape(l:word, '\') . '\m\)$'
  if l:before =~# l:pat
    let l:new_before = substitute(l:before, l:pat, '\1\2', '')
    call setline('.', l:new_before . l:after)
    call cursor(line('.'), strlen(l:new_before) + 1)
  endif
endfunction

" Smart <Tab> handler: confirm immediately if only 1 match, otherwise cycle
function! prose_markdown#math_unicode#tab() abort
  if !pumvisible()
    return "\<Tab>"
  endif
  let l:info = complete_info(['items', 'selected'])
  if len(l:info.items) == 1
    return l:info.selected == -1 ? "\<C-n>\<C-y>" : "\<C-y>"
  endif
  return "\<C-n>"
endfunction

" Smart <S-Tab> handler: cycle backwards in popup
function! prose_markdown#math_unicode#stab() abort
  return pumvisible() ? "\<C-p>" : "\<S-Tab>"
endfunction

" Smart <CR> handler: confirm selected popup entry without inserting newline
function! prose_markdown#math_unicode#cr() abort
  if pumvisible() && complete_info(['selected']).selected != -1
    return "\<C-y>"
  endif
  return "\<CR>"
endfunction

" Return 1 if math mode is active in the current buffer
function! prose_markdown#math_unicode#is_active() abort
  return get(b:, 'prose_markdown_math_mode', 0)
endfunction

" Return a statusline badge ('[MATH]' when active, '' otherwise)
function! prose_markdown#math_unicode#statusline() abort
  return get(b:, 'prose_markdown_math_mode', 0) ? '[MATH]' : ''
endfunction

" Enable predictive Unicode math mode in the current buffer
function! prose_markdown#math_unicode#enable() abort
  if get(b:, 'prose_markdown_math_mode', 0)
    return
  endif

  let b:prose_markdown_math_mode = 1
  let b:prose_markdown_math_cache = prose_markdown#math_unicode#get_symbols()
  let b:prose_markdown_math_saved_completeopt = &l:completeopt
  setlocal completeopt=menuone,noinsert,noselect

  inoremap <buffer> <expr> <Tab>   prose_markdown#math_unicode#tab()
  inoremap <buffer> <expr> <S-Tab> prose_markdown#math_unicode#stab()
  inoremap <buffer> <expr> <CR>    prose_markdown#math_unicode#cr()

  augroup ProseMarkdownMathMode
    autocmd! * <buffer>
    autocmd TextChangedI,TextChangedP <buffer> call <SID>OnTextChanged()
    autocmd CompleteDone <buffer> call <SID>OnCompleteDone()
  augroup END

  echohl ModeMsg | echo '-- MATH UNICODE MODE ON --' | echohl None
endfunction

" Disable predictive Unicode math mode in the current buffer
function! prose_markdown#math_unicode#disable() abort
  if !get(b:, 'prose_markdown_math_mode', 0)
    return
  endif

  let b:prose_markdown_math_mode = 0
  if exists('b:prose_markdown_math_saved_completeopt')
    let &l:completeopt = b:prose_markdown_math_saved_completeopt
    unlet b:prose_markdown_math_saved_completeopt
  endif

  silent! iunmap <buffer> <Tab>
  silent! iunmap <buffer> <S-Tab>
  silent! iunmap <buffer> <CR>

  augroup ProseMarkdownMathMode
    autocmd! * <buffer>
  augroup END

  echohl ModeMsg | echo '-- MATH UNICODE MODE OFF --' | echohl None
endfunction

" Toggle predictive Unicode math mode in the current buffer
function! prose_markdown#math_unicode#toggle() abort
  if get(b:, 'prose_markdown_math_mode', 0)
    call prose_markdown#math_unicode#disable()
  else
    call prose_markdown#math_unicode#enable()
  endif
endfunction

" Buffer-local setup called from ftplugin/markdown.vim
function! prose_markdown#math_unicode#setup_buffer() abort
  command! -buffer MdMathToggle call prose_markdown#math_unicode#toggle()
  command! -buffer MdMathOn     call prose_markdown#math_unicode#enable()
  command! -buffer MdMathOff    call prose_markdown#math_unicode#disable()

  let l:nkey = get(g:, 'prose_markdown_math_toggle_key', '<Leader>m')
  if !empty(l:nkey)
    execute 'nnoremap <buffer> <silent> ' . l:nkey . ' :MdMathToggle<CR>'
  endif

  let l:ikey = get(g:, 'prose_markdown_math_toggle_ikey', '<C-g>m')
  if !empty(l:ikey)
    execute 'inoremap <buffer> <silent> ' . l:ikey . ' <C-o>:MdMathToggle<CR>'
  endif
endfunction
