# vim-prose-markdown

*[Version française](README.fr.md)*

A lightweight, pure Vimscript plugin designed for long-form, technical, and literary Markdown writing in Vim.

## License

MIT License (see `LICENSE`).

## Features

- **Fast $O(n)$ structural folding**: automatically folds headings (`#`–`######`), fenced code blocks (` ``` ` / `~~~`), nested sub-lists, multi-line blockquotes (`>`), pipe tables (`|`), long single-line paragraphs, and optionally hard-wrapped multi-line paragraphs without external dependencies.
- **External-edit resilient fold persistence**: stores open fold signatures (full headings or first 5 words of a paragraph) in `.view/<filename>.folds` instead of fragile line numbers—preserving your view even after editing files on mobile or external editors.
- **Clean right-aligned fold display**: left-aligns the folded line text with a right-aligned `[lines, level]` badge (`en` and `fr` localization supported).
- **Live recalculation**: automatically realigns folds on structural edits or via `:MdFoldRefresh`.
- **Smart inline wrapping & toggling**: wraps or unwraps compound words (e.g. `cloche-pied`, `config.yaml`, `std::vector`) and visual selections (single-line or multi-line) without modifying `iskeyword` or clobbering the default register `"`, while preserving exact cursor position.
- **Predictive Unicode math input mode**: buffer-local toggleable mode (`:MdMathToggle`) that converts French mathematical words and multi-word phrases into Unicode symbols (`∀`, `∃`, `∈`, `ℝ`, `∇⋅`, Greek and Hebrew letters, operators, relations) via a non-intrusive predictive popup, with instant `<Tab>` confirmation and automatic left-space stripping for binary/postfix operators.
- **Visual-line prose navigation**: buffer-local `<Up>`, `<Down>`, `<Home>`, and `<End>` mappings navigate by wrapped visual lines (`gk`, `gj`, `g0`, `g$`) in Normal, Visual, and Insert modes (preserving completion popup navigation), while `Meta/Alt` (`<M-Up>`, `<M-Down>`, `<M-Home>`, `<M-End>`) preserves real-line navigation (`k`, `j`, `0`, `$`).
- **Smart Markdown table alignment & visual truncation**: one-key toggle (`<Leader>t`) between aligned and compact pipe tables respecting GFM column alignments (left, right, centered), Unicode display widths, and window width budgets—overflowing cells are visually truncated with a red `▸`/`◂` indicator (never altering the Markdown file), navigated cell-by-cell with `<Tab>`/`<S-Tab>` (preserving user mappings outside tables), and previewed on demand in a floating popup via `<Leader>c` (dismissed with `<Esc>`, `<Leader>c`, or leaving the cell).
- **Ergonomic heading level controls**: adjust Markdown ATX heading levels (`#`–`######`) with `<Leader>h` / `<Leader>H` (and `<C-g>h` / `<C-g>H` in Insert mode) while keeping cursor position and Insert mode intact—supports a transient repeatable submode (`<Leader>hhhH`, `1`–`6`, `0` without retyping `<Leader>`, with seamless key passthrough), direct `[count]` level setting/toggling (`1<Leader>h`–`6<Leader>h`), and bulk section shifting in Visual mode (ignoring prose and `#` comments inside fenced code blocks).
- **Markdown-aware paragraph toggle (single-line ↔ multi-line)**: one-key toggle (`<Leader>p` / `:MdParaToggle`, with optional `[count]` column width) between single-line and hard-wrapped multi-line paragraphs without `'joinspaces'` double spaces or register clobbering—preserves exact character-level cursor position across wraps/joins, respects French non-breaking spaces (`\u00a0`, `\u202f`) and inline code spans, handles blockquotes (`>`) and list items with hanging indents, and safely skips headings, tables, and fenced code blocks.

## Installation (Vundle)

```vim
Plugin 'hermocrates/vim-prose-markdown'
```

Then run `:PluginInstall`.

## Commands

| Command | Description |
| :--- | :--- |
| `:MdFoldRefresh` | Recompute the buffer fold tree immediately while preserving currently open folds. |
| `:MdMathToggle` | Toggle predictive Unicode math input mode in the current buffer. |
| `:MdMathOn` | Enable predictive Unicode math input mode in the current buffer. |
| `:MdMathOff` | Disable predictive Unicode math input mode in the current buffer. |
| `:MdTableToggle` | Toggle the Markdown pipe table under the cursor between aligned and compact form. |
| `:MdTableAlign` | Align the Markdown pipe table under the cursor (with visual truncation if wider than budget). |
| `:MdTableCompact` | Convert the Markdown pipe table under the cursor to compact form. |
| `:MdTableCellToggle` | Toggle a floating popup showing the full content of the current table cell (`<Esc>` or leaving the cell closes it). |
| `:MdTableNextCell` | Move to the start of the next table cell in Normal mode (skips separator row). |
| `:MdTablePrevCell` | Move to the start of the previous table cell in Normal mode (skips separator row). |
| `:[range]MdParaToggle [width]` | Toggle the current Markdown paragraph (or every paragraph in `[range]`, e.g. `:%MdParaToggle`) between single-line and hard-wrapped multi-line form. Passing `[width]` explicitly wraps/reflows to `[width]` columns. |

## Configuration

### 1. Structural Folding

```vim
" Enable/disable folding (default: 1)
let g:prose_markdown_fold_enabled = 1

" Persist open fold states across sessions (default: 1)
let g:prose_markdown_fold_persist = 1

" Local subdirectory for .folds files (default: '.view')
let g:prose_markdown_fold_dir = '.view'

" Leading words used for fold start signatures: N > 0 = first N words, 0 = full line (default: 5)
let g:prose_markdown_fold_sig_words = 5

" Fold hard-wrapped multi-line paragraphs of 2+ consecutive lines (default: 0)
let g:prose_markdown_fold_multiline_paragraphs = 0

" Fold badge language: 'en' or 'fr' (default: auto-detected from v:lang)
let g:prose_markdown_lang = 'fr'
```

*(Why `g:prose_markdown_fold_multiline_paragraphs` is disabled by default: `vim-prose-markdown` is designed around writing each paragraph on a single logical line with soft wrapping, which makes tracking text revisions and diffs much easier—editing a sentence does not reflow and mark every following line as changed. Enable this option if you work with hard-wrapped Markdown files containing multi-line paragraphs.)*

### 2. Inline Wrapping & Toggling

```vim
" Enable/disable inline wrap/toggle mappings in Markdown buffers (default: 1)
let g:prose_markdown_wrap_enabled = 1

" Internal connectors binding compound words (default: '-_.:')
" Connectors are only matched between keyword characters, never at word ends
" (e.g. 'cloche-pied.' wraps as '**cloche-pied**.').
let g:prose_markdown_word_connectors = '-_.:'

" Override default formats/mappings or define custom ones (default: {})
let g:prose_markdown_wrap_formats = {}
```

#### Default Formats & Keybindings

By default, mappings are active in **Normal** and **Visual** modes (`lhs`). Insert-mode mappings (`ilhs`) are disabled by default (`''`) to avoid unexpected triggers while typing.

| Format name | `open` | `close` | Default `lhs` (Normal / Visual) | Default `ilhs` (Insert) |
| :--- | :--- | :--- | :--- | :--- |
| `bold` | `**` | `**` | `<Leader>b` | `''` |
| `italic` | `*` | `*` | `<Leader>i` | `''` |
| `strike` | `~~` | `~~` | `<Leader>s` | `''` |
| `code` | `` ` `` | `` ` `` | `<Leader>c` | `''` |
| `comment` | `<!-- ` | ` -->` | `<Leader>k` | `''` |
| `parens` | `(` | `)` | `<Leader>(` | `''` |
| `brackets` | `[` | `]` | `<Leader>[` | `''` |
| `guillemets` | `«\u00a0` | `\u00a0»` | `<Leader>g` | `''` |
| `math` | `$` | `$` | `<Leader>m` | `''` |
| `math_block` | `$$` | `$$` | `<Leader>M` | `''` |

#### Overriding Formats & Keybindings

`g:prose_markdown_wrap_formats` is **merged** with the defaults—you only need to specify the keys you want to change:

- **Change a keybinding**: override `lhs` and/or `ilhs`.
- **Disable a default mapping**: set `lhs` (or `ilhs`) to `''`.
- **Add a custom format**: define a new entry with `open`, `close`, `lhs`, and `ilhs`.

```vim
let g:prose_markdown_wrap_formats = {
      \ 'bold':       {'lhs': '<Esc>b', 'ilhs': '<Esc>b'},
      \ 'italic':     {'lhs': '<Esc>i', 'ilhs': '<Esc>i'},
      \ 'guillemets': {'lhs': '«»', 'ilhs': '«»'},
      \ 'math':       {'lhs': '<Leader>$'},
      \ 'math_block': {'lhs': ''},
      \ 'kbd':        {'open': '<kbd>', 'close': '</kbd>', 'lhs': '<Leader>K', 'ilhs': ''},
      \ }
```

### 3. Predictive Unicode Math Input Mode

```vim
" Enable/disable predictive Unicode math mode setup in Markdown buffers (default: 1)
let g:prose_markdown_math_enabled = 1

" Normal-mode toggle mapping (default: '<Leader>m'; set to '' to disable)
let g:prose_markdown_math_toggle_key = '<Leader>m'

" Insert-mode toggle mapping (default: '<C-g>m'; set to '' to disable)
let g:prose_markdown_math_toggle_ikey = '<C-g>m'

" Add, override, or disable math symbol triggers (default: {})
let g:prose_markdown_math_symbols = {}
```

*(Note: By default, `g:prose_markdown_math_toggle_key` also uses `<Leader>m` in Normal mode. If you use both the inline `$...$` wrapper and Unicode math mode, remap one of them—for example `let g:prose_markdown_math_toggle_key = '<Leader>u'` or `'math': {'lhs': '<Leader>$'}`.)*

#### How the Predictive Popup Works

- **Trigger thresholds**:
  - Single uppercase set letters (`R`, `Z`, `N`, `Q`, `C`, `P`, `K`) trigger on **1 character** (`ℝ`, `ℤ`, `ℕ`, `ℚ`, `ℂ`, `ℙ`, `𝕂`).
  - All other triggers (lowercase words, capitalized Greek letters such as `Sigma` → `Σ`, and multi-word phrases up to 4 words such as `il existe un unique` → `∃!`) activate starting at **2 characters**. Single lowercase letters (`x`, `y`, `n`) never open the popup.
  - French accents are normalized automatically (`integrale` and `intégrale` both match `∫`).
- **Popup navigation (while math mode is active)**:
  - `<Tab>`: immediately confirms and inserts the symbol if only **1 match** remains; otherwise cycles forward through candidates.
  - `<S-Tab>`: cycles backward through candidates.
  - `<CR>`: confirms the highlighted candidate without inserting a newline.
- **Automatic spacing (`tight_left`)**:
  - Binary operators, relations, set membership, and postfix symbols (`∈`, `∉`, `⊂`, `×`, `⋅`, `∘`, `>0`, `≤`, `≥`, `≠`, `→`, `↦`, `′`, etc.) automatically remove a single separating space after a left operand upon confirmation (e.g. typing `x` + `dans` + `<Tab>` produces `x∈`; typing `ε` + `positif` + `<Tab>` produces `ε>0`).
  - Prefix symbols (`∀`, `∃`, `:`, Greek letters, `∫`, `∇`, etc.) preserve preceding whitespace.

#### Customizing Symbols (`g:prose_markdown_math_symbols`)

`g:prose_markdown_math_symbols` is merged with the built-in dictionary:

- **Override a built-in symbol**: map its trigger to a new string or dictionary (`{'word': ..., 'menu': ..., 'tight_left': 0|1}`).
- **Disable a built-in trigger**: map it to `''`.
- **Add a custom trigger**: define a new key with a string or dictionary.

```vim
let g:prose_markdown_math_symbols = {
      \ 'positif': '≥0',
      \ 'et':      '',
      \ 'dans':    {'word': '∈', 'tight_left': 0},
      \ 'hbar':    {'word': 'ℏ', 'menu': '[phys]', 'tight_left': 0},
      \ }
```

#### Statusline Integration

Use `prose_markdown#math_unicode#statusline()` in your `'statusline'` to display `[MATH]` whenever the mode is active in the current buffer:

```vim
set statusline+=%{prose_markdown#math_unicode#statusline()}
```

### 4. Visual-Line Prose Navigation

```vim
" Enable/disable visual-line prose navigation in Markdown buffers (default: 1)
let g:prose_markdown_nav_enabled = 1

" Set buffer-local wrap display options: wrap, linebreak, nolist, display+=lastline (default: 1)
let g:prose_markdown_nav_wrap_options = 1
```

#### Keybindings (Normal, Visual, and Insert modes)

| Key | Action | Modes |
| :--- | :--- | :--- |
| `<Up>` / `<Down>` | Move up / down one **visual** line (`gk` / `gj`; navigates completion popup when open in Insert mode) | Normal, Visual, Insert |
| `<Home>` / `<End>` | Jump to start / end of **visual** line (`g0` / `g$`) | Normal, Visual, Insert |
| `<M-Up>` / `<M-Down>` | Move up / down one **real** line (`k` / `j`) | Normal, Visual, Insert |
| `<M-Home>` / `<M-End>` | Jump to start / end of **real** line (`0` / `$`) | Normal, Visual, Insert |

### 5. Markdown Table Alignment & Visual Truncation

```vim
" Enable/disable Markdown pipe table tools (default: 1)
let g:prose_markdown_table_enabled = 1

" Normal-mode toggle keybinding (default: '<Leader>t'; '' to disable)
let g:prose_markdown_table_toggle_key = '<Leader>t'

" Normal-mode cell preview popup toggle inside tables (default: '<Leader>c'; '' to disable)
" Outside tables, delegates seamlessly to any pre-existing mapping (e.g. inline code wrap).
let g:prose_markdown_table_cell_key = '<Leader>c'

" Normal-mode cell-to-cell navigation inside tables (default: '<Tab>' / '<S-Tab>'; '' to disable)
" Outside tables (or on folded tables), preserves any pre-existing vimrc mappings.
let g:prose_markdown_table_next_cell_key = '<Tab>'
let g:prose_markdown_table_prev_cell_key = '<S-Tab>'

" Compact format: 0 = ultra-compact ('|a|b|'), 1 = spaced ('| a | b |') (default: 0)
let g:prose_markdown_table_compact_spaces = 0

" Max displayed aligned table width: 0 = auto window width, >0 = explicit, -1 = unlimited (default: 0)
let g:prose_markdown_table_max_width = 0

" Visual truncation indicator characters for overflowing cells (default: '▸' / '◂')
let g:prose_markdown_table_truncate_right_char = '▸'
let g:prose_markdown_table_truncate_left_char  = '◂'

" Temporarily switch to 'nowrap' while cursor is inside a wide aligned table so Conceal renders on 1 line per row (default: 1)
let g:prose_markdown_table_auto_nowrap = 1

" Enable lightweight O(n) syntax highlighting for Markdown pipe tables (default: 0)
let g:prose_markdown_table_syntax_enabled = 0
```

- **GFM-safe visual truncation**: when an aligned table exceeds the available width, short columns keep their natural width and remaining width is shared across wide columns. Overflowing cells are hidden visually using Vim `Conceal` + virtual text (`ProseMarkdownTableTruncate`, red by default) without ever modifying the underlying Markdown file. Entering Insert mode temporarily reveals the raw cell for clean editing.
- **On-demand full-cell popup & cell navigation**: press `<Leader>c` inside a table to toggle a floating popup showing the cell's full content (dismiss with `<Esc>`, `<Leader>c`, or by leaving the cell). Use `<Tab>` / `<S-Tab>` in Normal mode to jump between cells; outside tables, your existing `.vimrc` / plugin mappings on `<Tab>`, `<S-Tab>`, and `<Leader>c` are automatically preserved. (`balloonexpr` is also wired for mouse hover when `balloonevalterm`/`ballooneval` is enabled.)
- **Syntax compatibility note**: Vim's built-in Markdown syntax works smoothly with aligned tables. Some third-party Markdown syntax plugins define a heavy multi-line `markdownTableHeader` regex that can cause noticeable lag on wide aligned separator rows; if detected, `vim-prose-markdown` prints a one-time warning.

### 6. Heading Level Controls

```vim
" Enable/disable Markdown heading level keybindings (default: 1)
let g:prose_markdown_heading_enabled = 1

" Normal/Visual-mode keybindings to increase/decrease '#' depth ('' to disable)
let g:prose_markdown_heading_inc_key = '<Leader>h'
let g:prose_markdown_heading_dec_key = '<Leader>H'

" Insert-mode keybindings to increase/decrease '#' depth ('' to disable)
let g:prose_markdown_heading_inc_ikey = '<C-g>h'
let g:prose_markdown_heading_dec_ikey = '<C-g>H'

" Transient repeatable submode after <Leader>h / <Leader>H (default: 1)
" Press h/H (or 1-6, 0) repeatedly without retyping <Leader>; any other key exits and runs normally.
let g:prose_markdown_heading_repeat = 1
```

#### Keybindings (Normal, Visual, and Insert modes)

| Key | Action | Modes |
| :--- | :--- | :--- |
| `<Leader>h` | Add one `#` (`text` → `# ` → `## ` … `###### `) and enter transient repeat mode (`h`: `+#`, `H`: `-#`, `1`–`6`: level, `0`: clear). With `[count]` (`1<Leader>h`–`6<Leader>h`), set level directly or toggle back to plain text if already at that level. | Normal, Visual |
| `<Leader>H` | Remove one `#` (`### ` → `## ` → `# ` → plain text) and enter transient repeat mode. With `[count]`, remove `[count]` `#`s. | Normal, Visual |
| `<C-g>h` / `<C-g>H` | Add / remove one `#` on the current line without leaving Insert mode or moving the cursor off your text. | Insert |

- **Transient repeatable submode**: press `<Leader>h` once, then chain `h`, `H`, `1`–`6`, or `0` directly (e.g. `<Leader>hhh` → `###`, `<Leader>hhhhH` → `###`). Pressing `<Esc>`/`<CR>` or **any other key** (`<Down>`, `o`, `A`, `i`, `:`, etc.) exits immediately and executes that key normally. Set `g:prose_markdown_heading_repeat = 0` to disable.
- **Smart Visual mode**: when a Visual selection already contains headings, `<Leader>h` / `<Leader>H` shifts only those headings (leaving prose paragraphs and `#` comments inside fenced code blocks untouched, and keeping the same target lines throughout a repeat session so `H` followed by `h` cleanly restores H1 headings). When the selection contains no headings, `<Leader>h` (or `[count]<Leader>h`) promotes non-blank selected lines into headings.

### 7. Paragraph Toggle (Single-Line ↔ Multi-Line)

```vim
" Enable/disable Markdown paragraph toggle command and keybinding (default: 1)
let g:prose_markdown_para_enabled = 1

" Normal/Visual-mode keybinding to toggle paragraph wrapping ('' to disable)
let g:prose_markdown_para_toggle_key = '<Leader>p'

" Target wrap width for splitting: 0 = buffer 'textwidth' (or 80 if 0), >0 = explicit columns
let g:prose_markdown_para_width = 0
```

#### Keybinding (Normal and Visual modes)

| Key | Action | Modes |
| :--- | :--- | :--- |
| `<Leader>p` | Toggle the current paragraph between single-line (joined without `'joinspaces'` double spaces) and hard-wrapped multi-line form. In Visual mode, joins all paragraphs if any is multi-line, or splits all if all are single-line. Accepts `[count]` to force wrapping/reflowing to `[count]` columns (e.g. `72<Leader>p`). | Normal, Visual |

- **Exact cursor & typography preservation**: tracks your exact character offset inside the paragraph across splits and joins, preserves UTF-8 display widths, never splits on French non-breaking spaces (`\u00a0`, `\u202f`), keeps inline code spans (`` `...` ``) intact, and never modifies the default register `"` or search history `/`.
- **Markdown-aware boundaries**: works cleanly on plain paragraphs, blockquotes (`>` prefixes preserved on every line), and list items (`-`, `*`, `+`, `1.`, `- [ ]` with hanging indentation), while safely leaving headings, fenced code blocks, pipe tables, and horizontal rules untouched.

## Roadmap

- French typography helpers
- Unicode math to LaTeX conversion
- Repetition radar and local MyThes synonym lookup