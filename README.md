# vim-prose-markdown

A lightweight, pure Vimscript plugin designed for long-form and literary Markdown writing in Vim.

## License

MIT License (see LICENSE).

## Features

- **Fast $O(n)$ structural folding**: automatically folds headings (`#`–`######`), fenced code blocks (` ``` ` / `~~~`), nested sub-lists, and long single-line paragraphs without external dependencies.
- **External-edit resilient fold persistence**: stores open fold signatures (full headings or first 5 words of a paragraph) in `.view/<filename>.folds` instead of fragile line numbers—preserving your view even after editing files on mobile or external editors.
- **Clean right-aligned fold display**: left-aligns the folded line text with a right-aligned `[lines, level]` badge (`en` and `fr` localization supported).
- **Live recalculation**: automatically realigns folds on structural edits or via `:MdFoldRefresh`.

## Installation (Vundle)

```vim
Plugin 'hermocrates/vim-prose-markdown.git'
```
Then run `:PluginInstall`.

## Configuration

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

## Roadmap

- Blockquote (>) folding
- Visual-line prose navigation and French typography helpers
- Repetition radar and local MyThes synonym lookup

