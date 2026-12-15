# General Project Documentation

This is a short introductory paragraph that fits on a single visual line and must therefore remain unfolded.

Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed non risus. Suspendisse lectus tortor, dignissim sit amet, adipiscing nec, ultricies sed, dolor. Cras elementum ultrices diam. Maecenas ligula massa, varius a, semper congue, euismod non, mi. Proin porttitor, orci nec nonummy molestie, enim est eleifend mi, non fermentum diam nisl sit amet erat.

## Architecture and Components

* First item of a flat list (must remain unfolded)
* Second item of a flat list
* Third item of a flat list

### Nested List Hierarchy

* Level 1 parent item (must be foldable)
  * Level 2a child item
  * Level 2b child item (must also be foldable)
    * Level 3a grandchild item
    * Level 3b grandchild item
  * Level 2c child item
* Another level 1 parent item without children (must remain unfolded)

### System Configuration and Code Blocks

Duis semper. Duis arcu massa, scelerisque vitae, consequat in, pretium a, enim. Pellentesque congue. Ut in risus volutpat libero pharetra tempor. Cras vestibulum bibendum augue. Praesent egestas leo in pede. Praesent blandit odio eu enim.

```bash
# This comment starting with a hash must NOT be treated as an H1 heading
enable_uart=1
# Neither should this comment
dtoverlay=miniuart-bt
```
## Blockquotes

> A short single-line quote (must remain unfolded).

> First line of a multi-line blockquote (must fold with the 1st blank line below).
> Second line of the blockquote.
>
>> Nested line inside the same blockquote.

A paragraph right after the folded blockquote.

> Multi-line quote without a trailing blank line.
> Second line directly before a heading.
## Pipe Tables

|Name|Role|
|---|---|
|Vim|Editor|
|Markdown|Markup|

A paragraph right after the folded table.

## Additional Notes

This is a hard-wrapped multi-line paragraph spanning
three consecutive lines without blank lines inside.
It remains unfolded by default and folds when `g:prose_markdown_fold_multiline_paragraphs = 1`.

A final short paragraph before the end of the file.

