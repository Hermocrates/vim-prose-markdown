" vim-prose-markdown - Predictive Unicode math input mode for light prose
" Location: autoload/prose_markdown/math_unicode.vim
" License: MIT

" ============================================================================
" Default symbol dictionary
" Format: [trigger, unicode_symbol, category_label]
" Single uppercase letters (R, Z, N, Q, C, P, K) trigger on 1 character.
" All other triggers activate starting at 2 characters.
" ============================================================================
let s:default_symbols = [
      \ ['pour tout',          '∀',  '[logic]'],
      \ ['quel que soit',      '∀',  '[logic]'],
      \ ['il existe',          '∃',  '[logic]'],
      \ ['il existe un unique','∃!', '[logic]'],
      \ ["il n'existe pas",    '∄',  '[logic]'],
      \ ['tel que',            ':',  '[logic]'],
      \ ['non',                '¬',  '[logic]'],
      \ ['negation',           '¬',  '[logic]'],
      \ ['et',                 '∧',  '[logic]'],
      \ ['ou',                 '∨',  '[logic]'],
      \ ['implique',           '⇒',  '[logic]'],
      \ ['reciproque',         '⇐',  '[logic]'],
      \ ['equivalent a',       '⇔',  '[logic]'],
      \ ['ssi',                '⇔',  '[logic]'],
      \ ['tend vers',          '→',  '[arrow]'],
      \ ['fleche',             '→',  '[arrow]'],
      \ ['associe',            '↦',  '[arrow]'],
      \ ['envoie sur',         '↦',  '[arrow]'],
      \ ['dans',               '∈',  '[set]'],
      \ ['appartient',         '∈',  '[set]'],
      \ ['appartenant a',      '∈',  '[set]'],
      \ ["n'appartient pas",   '∉',  '[set]'],
      \ ['non appartenant',    '∉',  '[set]'],
      \ ['inclus',             '⊂',  '[set]'],
      \ ['inclus ou egal',     '⊆',  '[set]'],
      \ ['non inclus',         '⊄',  '[set]'],
      \ ['union',              '∪',  '[set]'],
      \ ['inter',              '∩',  '[set]'],
      \ ['intersection',       '∩',  '[set]'],
      \ ['prive de',           '∖',  '[set]'],
      \ ['vide',               '∅',  '[set]'],
      \ ['ensemble vide',      '∅',  '[set]'],
      \ ['N',                  'ℕ',  '[set]'],
      \ ['naturels',           'ℕ',  '[set]'],
      \ ['Z',                  'ℤ',  '[set]'],
      \ ['entiers',            'ℤ',  '[set]'],
      \ ['Q',                  'ℚ',  '[set]'],
      \ ['rationnels',         'ℚ',  '[set]'],
      \ ['R',                  'ℝ',  '[set]'],
      \ ['reels',              'ℝ',  '[set]'],
      \ ['C',                  'ℂ',  '[set]'],
      \ ['complexes',          'ℂ',  '[set]'],
      \ ['P',                  'ℙ',  '[set]'],
      \ ['premiers',           'ℙ',  '[set]'],
      \ ['proba',              'ℙ',  '[set]'],
      \ ['K',                  '𝕂',  '[set]'],
      \ ['corps',              '𝕂',  '[set]'],
      \ ['fois',               '×',  '[op]'],
      \ ['produit',            '×',  '[op]'],
      \ ['croix',              '×',  '[op]'],
      \ ['point',              '⋅',  '[op]'],
      \ ['scalaire',           '⋅',  '[op]'],
      \ ['point median',       '·',  '[op]'],
      \ ['etoile',             '∗',  '[op]'],
      \ ['convolution',        '∗',  '[op]'],
      \ ['rond',               '∘',  '[op]'],
      \ ['compose',            '∘',  '[op]'],
      \ ['tenseur',            '⊗',  '[op]'],
      \ ['somme directe',      '⊕',  '[op]'],
      \ ['plus ou moins',      '±',  '[op]'],
      \ ['moins ou plus',      '∓',  '[op]'],
      \ ['divise par',         '÷',  '[op]'],
      \ ['divise',             '∣',  '[op]'],
      \ ['ne divise pas',      '∤',  '[op]'],
      \ ['positif',            '>0', '[rel]'],
      \ ['strictement positif','>0', '[rel]'],
      \ ['positif ou nul',     '≥0', '[rel]'],
      \ ['negatif',            '<0', '[rel]'],
      \ ['strictement negatif','<0', '[rel]'],
      \ ['negatif ou nul',     '≤0', '[rel]'],
      \ ['different',          '≠',  '[rel]'],
      \ ['inferieur ou egal',  '≤',  '[rel]'],
      \ ['superieur ou egal',  '≥',  '[rel]'],
      \ ['tres inferieur',     '≪',  '[rel]'],
      \ ['tres superieur',     '≫',  '[rel]'],
      \ ['environ',            '≈',  '[rel]'],
      \ ['asymptotique',       '≃',  '[rel]'],
      \ ['equivalent',         '∼',  '[rel]'],
      \ ['congru',             '≡',  '[rel]'],
      \ ['identique',          '≡',  '[rel]'],
      \ ['proportionnel',      '∝',  '[rel]'],
      \ ['defini par',         '≔',  '[rel]'],
      \ ['perpendiculaire',    '⊥',  '[geom]'],
      \ ['orthogonal',         '⊥',  '[geom]'],
      \ ['parallele',          '∥',  '[geom]'],
      \ ['angle',              '∠',  '[geom]'],
      \ ['degre',              '°',  '[geom]'],
      \ ['integrale',          '∫',  '[calc]'],
      \ ['integrale double',   '∬',  '[calc]'],
      \ ['integrale triple',   '∭',  '[calc]'],
      \ ['integrale fermee',   '∮',  '[calc]'],
      \ ['contour',            '∮',  '[calc]'],
      \ ['d rond',             '∂',  '[calc]'],
      \ ['derivee partielle',  '∂',  '[calc]'],
      \ ['nabla',              '∇',  '[calc]'],
      \ ['grad',               '∇',  '[calc]'],
      \ ['gradient',           '∇',  '[calc]'],
      \ ['div',                '∇⋅', '[calc]'],
      \ ['divergence',         '∇⋅', '[calc]'],
      \ ['rot',                '∇∧', '[calc]'],
      \ ['rotationnel',        '∇∧', '[calc]'],
      \ ['rot x',              '∇×', '[calc]'],
      \ ['curl',               '∇×', '[calc]'],
      \ ['laplacien',          '∆',  '[calc]'],
      \ ['laplacien nabla',    '∇²', '[calc]'],
      \ ['dalembertien',       '□',  '[calc]'],
      \ ['box',                '□',  '[calc]'],
      \ ['prime',              '′',  '[calc]'],
      \ ['seconde',            '″',  '[calc]'],
      \ ['racine',             '√',  '[calc]'],
      \ ['racine cubique',     '∛',  '[calc]'],
      \ ['racine quatrieme',   '∜',  '[calc]'],
      \ ['somme',              '∑',  '[calc]'],
      \ ['produit grand',      '∏',  '[calc]'],
      \ ['infini',             '∞',  '[calc]'],
      \ ['alpha',              'α',  '[greek]'],
      \ ['beta',               'β',  '[greek]'],
      \ ['gamma',              'γ',  '[greek]'],
      \ ['delta',              'δ',  '[greek]'],
      \ ['epsilon',            'ε',  '[greek]'],
      \ ['varepsilon',         'ϵ',  '[greek]'],
      \ ['zeta',               'ζ',  '[greek]'],
      \ ['eta',                'η',  '[greek]'],
      \ ['theta',              'θ',  '[greek]'],
      \ ['vartheta',           'ϑ',  '[greek]'],
      \ ['iota',               'ι',  '[greek]'],
      \ ['kappa',              'κ',  '[greek]'],
      \ ['lambda',             'λ',  '[greek]'],
      \ ['mu',                 'μ',  '[greek]'],
      \ ['nu',                 'ν',  '[greek]'],
      \ ['xi',                 'ξ',  '[greek]'],
      \ ['omicron',            'ο',  '[greek]'],
      \ ['pi',                 'π',  '[greek]'],
      \ ['rho',                'ρ',  '[greek]'],
      \ ['sigma',              'σ',  '[greek]'],
      \ ['varsigma',           'ς',  '[greek]'],
      \ ['tau',                'τ',  '[greek]'],
      \ ['upsilon',            'υ',  '[greek]'],
      \ ['phi',                'φ',  '[greek]'],
      \ ['varphi',             'ϕ',  '[greek]'],
      \ ['chi',                'χ',  '[greek]'],
      \ ['psi',                'ψ',  '[greek]'],
      \ ['omega',              'ω',  '[greek]'],
      \ ['Alpha',              'Α',  '[GREEK]'],
      \ ['Beta',               'Β',  '[GREEK]'],
      \ ['Gamma',              'Γ',  '[GREEK]'],
      \ ['Delta',              'Δ',  '[GREEK]'],
      \ ['Epsilon',            'Ε',  '[GREEK]'],
      \ ['Zeta',               'Ζ',  '[GREEK]'],
      \ ['Eta',                'Η',  '[GREEK]'],
      \ ['Theta',              'Θ',  '[GREEK]'],
      \ ['Iota',               'Ι',  '[GREEK]'],
      \ ['Kappa',              'Κ',  '[GREEK]'],
      \ ['Lambda',             'Λ',  '[GREEK]'],
      \ ['Mu',                 'Μ',  '[GREEK]'],
      \ ['Nu',                 'Ν',  '[GREEK]'],
      \ ['Xi',                 'Ξ',  '[GREEK]'],
      \ ['Omicron',            'Ο',  '[GREEK]'],
      \ ['Pi',                 'Π',  '[GREEK]'],
      \ ['Rho',                'Ρ',  '[GREEK]'],
      \ ['Sigma',              'Σ',  '[GREEK]'],
      \ ['Tau',                'Τ',  '[GREEK]'],
      \ ['Upsilon',            'Υ',  '[GREEK]'],
      \ ['Phi',                'Φ',  '[GREEK]'],
      \ ['Chi',                'Χ',  '[GREEK]'],
      \ ['Psi',                'Ψ',  '[GREEK]'],
      \ ['Omega',              'Ω',  '[GREEK]'],
      \ ['aleph',              'ℵ',  '[hebrew]'],
      \ ['beth',               'ℶ',  '[hebrew]'],
      \ ['gimel',              'ℷ',  '[hebrew]'],
      \ ['daleth',             'ℸ',  '[hebrew]'],
      \ ['cqfd',               '∎',  '[misc]'],
      \ ['points',             '…',  '[misc]'],
      \ ['suspension',         '…',  '[misc]'],
      \ ['points milieu',      '⋯',  '[misc]'],
      \ ['l rond',             'ℓ',  '[misc]'],
      \ ['h barre',            'ℏ',  '[misc]'],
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
    if has_key(l:overrides, l:trig)
      let l:seen[l:trig] = 1
      let l:ov = l:overrides[l:trig]
      " Setting a trigger to an empty string disables it
      if type(l:ov) == v:t_string
        if !empty(l:ov)
          call add(l:entries, [l:trig, l:ov, l:item[2]])
        endif
      elseif type(l:ov) == v:t_dict && !empty(get(l:ov, 'word', ''))
        call add(l:entries, [l:trig, l:ov.word, get(l:ov, 'menu', l:item[2])])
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
      call add(l:entries, [l:trig, l:val, '[custom]'])
    elseif type(l:val) == v:t_dict && !empty(get(l:val, 'word', ''))
      call add(l:entries, [l:trig, l:val.word, get(l:val, 'menu', '[custom]')])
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
