# vim-prose-markdown

A lightweight, pure Vimscript plugin designed for long-form and literary Markdown writing in Vim.

## License

MIT License (see LICENSE).

## Features

- **Fast $O(n)$ structural folding**: automatically folds headings (`#`–`######`), fenced code blocks (` ``` ` / `~~~`), nested sub-lists, and long single-line paragraphs without external dependencies.
- **External-edit resilient fold persistence**: stores open fold signatures (full headings or first 5 words of a paragraph) in `.view/<filename>.folds` instead of fragile line numbers—preserving your view even after editing files on mobile or external editors.
- **Clean right-aligned fold display**: left-aligns the folded line text with a right-aligned `[lines, level]` badge (`en` and `fr` localization supported).
- **Live recalculation**: automatically realigns folds on structural edits or via `:MdFoldRefresh`.
- **Smart inline wrapping & toggling**: wraps or unwraps compound words (e.g. `cloche-pied`, `config.yaml`, `std::vector`) and visual selections (single-line or multi-line) without modifying `iskeyword` or clobbering the default register `"`, while preserving exact cursor position.

## Installation (Vundle)

```vim
Plugin 'hermocrates/vim-prose-markdown.git'
```
Then run `:PluginInstall`.

## Configuration

### Structural Folding

```vim
" Enable/disable folding (default: 1)
let g:prose_markdown_fold_enabled = 1

" Persist open fold states across sessions (default: 1)
let g:prose_markdown_fold_persist = 1

" Local subdirectory for .folds files (default: '.view')
let g:prose_markdown_fold_dir = '.view'

" Fold badge language: 'en' or 'fr' (default: auto-detected from v:lang)
let g:prose_markdown_lang = 'fr'
```

### Inline Wrapping & Toggling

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

Example in `~/.vim/vimrc`:

```vim
let g:prose_markdown_wrap_formats = {
      \ 'bold':       {'lhs': '<Esc>b', 'ilhs': '<Esc>b'},
      \ 'italic':     {'lhs': '<Esc>i', 'ilhs': '<Esc>i'},
      \ 'guillemets': {'lhs': '«»', 'ilhs': '«»'},
      \ 'math_block': {'lhs': ''},
      \ 'kbd':        {'open': '<kbd>', 'close': '</kbd>', 'lhs': '<Leader>K', 'ilhs': ''},
      \ }
```

## Roadmap

- Blockquote (`>`) folding
- Visual-line prose navigation and French typography helpers
- Repetition radar and local MyThes synonym lookup