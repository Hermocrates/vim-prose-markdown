# Markdown Table Alignment & Visual Truncation Test Suite

Use this file to test `autoload/prose_markdown/table.vim` with `<Leader>t` (`:MdTableToggle`), `:MdTableAlign`, and `:MdTableCompact`.

## 1. Basic GFM Alignments & Unicode Display Widths

Press `<Leader>t` inside the table below twice:
- First press: aligns all columns respecting left (`:---`), center (`:---:`), right (`---:`), and default (`---` -> left) alignments, including French accents and Unicode math symbols.
- Second press: returns to ultra-compact form (`|a|b|`) by default (`g:prose_markdown_table_compact_spaces = 0`), preserving `:` markers.

|Item|Symbole|Quantité|Notes|
|:---|:---:|---:|---|
|Intégrale|∫|12|Fonction continue|
|Appartenance|∈|1024|x ∈ ℝ et `a | b`|
|Échappement|α \| β|7|Guillemets « français »|

## 2. Wide Table with Visual Truncation (`▸` / `◂`) & Floating Popup

Place the cursor inside the table below and press `<Leader>t`:
- Short columns (`ID`, `Code`) keep their natural widths.
- Wide columns (`Description`, `Right-Aligned Detail`) share the remaining window width.
- Overflowing cells display a red `▸` (left/center) or `◂` (right) without altering the file text.
- Navigate cell-by-cell in Normal mode with `<Tab>` and `<S-Tab>` (separator row is skipped automatically; your existing mappings are preserved outside tables).
- Press `<Leader>c` on any cell to toggle a floating popup showing its complete text; dismiss it with `<Esc>`, `<Leader>c`, or by leaving the cell.
- Press `i` to enter Insert mode: overlays hide cleanly so you can edit the full cell; press `<Esc>` to restore.

|ID|Code|Description|Right-Aligned Detail|
|:---|:---:|---|---:|
|1|OK|Short entry|42|
|2|WARN|This is an intentionally very long description cell that exceeds the available column width budget in a normal terminal window so that visual truncation kicks in cleanly|A very long right-aligned remark that gets truncated on the left with a red triangle|
|3|ERR|Another lengthy prose explanation containing accented characters (éèêàç) and math symbols (∀ε>0, ∃δ>0) to verify multibyte display-width alignment|1234567890|

## 3. Table Folding

Notice that each table above can also be folded as a single structural block (`zc` / `zo`), including the first trailing blank line.
