# Paragraph Toggle Test Suite

Use this file to test `autoload/prose_markdown/paragraph.vim` (`<Leader>p`, `:MdParaToggle`).

## 1. Multi-Line ↔ Single-Line Toggle & Exact Cursor Tracking

Place the cursor on the letter `e` of `elegant` on line 3 below, press `<Leader>p` twice (or `<Leader>p` then `60<Leader>p`):
- 1st press joins into a single line with **no double spaces** after periods (`Sentence one. Sentence two.`), even with `'joinspaces'` enabled, without collapsing the paragraph or folds below.
- 2nd press splits back into hard-wrapped lines.
- Cursor stays on the exact letter `e` of `elegant` across both directions.

First sentence ends with a period.
Second sentence also ends with a question mark?
Third line contains the word elegant and inline code `a  b` whose
internal double space must be preserved when joining or splitting.

## 2. Single-Line Paragraph Split with French Non-Breaking Spaces

Press `50<Leader>p` (or `<Leader>p`) on the paragraph below:
- French non-breaking spaces (`« guillemets »`, `remarque :`) must never be broken across lines.

Voici un paragraphe monoligne contenant des « guillemets » et une remarque : la ponctuation haute reste toujours soudée au mot précédent sans jamais se retrouver orpheline en début de ligne.

## 3. Blockquotes & List Items (Hanging Indentation)

Test `<Leader>p` and `60<Leader>p` inside the blockquote and inside each list item below:
- Blockquote lines keep their `> ` prefix without merging across the bare `>` separator.
- List items wrap with clean hanging indentation and never merge into adjacent list items.

> First blockquote paragraph that spans multiple lines
> and should join and split cleanly while keeping
> the quote marker on every line.
>
> Second blockquote paragraph separated by a bare quote line.

- First list item whose description spans across
  several wrapped lines with hanging indentation
  and must stay separate from the next item.
- Second list item that can be split or joined independently without affecting the first item.

## 4. Whole-Range / Visual Mode Safety

Select from the heading below to the end of the file in Visual Line mode (`V`) and press `<Leader>p` twice (or run `:%MdParaToggle`):
- Headings, fenced code blocks, and pipe tables must remain untouched.

### Untouched Heading

```python
# Code block lines must
# never be joined or wrapped
```

| Col A | Col B |
| :--- | :--- |
| Cell 1 | Cell 2 |

Final paragraph at the very end of the file
spanning two lines to verify end-of-buffer handling.
