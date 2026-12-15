# Heading Level Controls Test Suite

Use this file to test `autoload/prose_markdown/heading.vim` across Normal, Insert, and Visual modes.

## 1. Incremental Depth & Transient Repeat (`<Leader>h` / `<Leader>H`)

Place the cursor on the word `Title` below and type `<Leader>hhhH` (without retyping `<Leader>`):
- `<Leader>h`: `# Sample Title` (cursor stays on `T`, repeat prompt appears)
- `h`: `## Sample Title`
- `h`: `### Sample Title`
- `H`: steps back to `## Sample Title`
- Press `0` to clear, `3` to jump to `###`, or any motion/edit key (`<Down>`, `A`, `o`, `<Esc>`) to exit seamlessly.

Sample Title

## 2. Direct Level & Toggle (`[count]<Leader>h` / `[count]<Leader>H`)

- On the line below, press `2<Leader>h` -> `## Direct Level Example`.
- Press `3<Leader>h` -> `### Direct Level Example` (clean replacement, never `### ##`).
- Press `3<Leader>h` again -> `Direct Level Example` (toggles back to plain text).
- Press `4<Leader>h` then `2<Leader>H` -> `## Direct Level Example`.

Direct Level Example

## 3. Insert Mode (`<C-g>h` / `<C-g>H`)

- Press `A` at the end of the line below, trigger `<C-g>h` twice, and keep typing: cursor stays at end of line in Insert mode.
- Open a blank line (`o`), trigger `<C-g>h` twice, and type `New Section` -> `## New Section`.

Typing at the end of a line

## 4. Visual Mode Section Shifting (Code-Block Safe)

Select the entire block below (from `# Chapter` down to `### Subsection`) in Visual Line mode (`V`) and press `<Leader>h` then `<Leader>H`:
- Headings shift together (`#` <-> `##`, `###` <-> `####`).
- Regular paragraphs and the `# comment` inside the fenced code block stay untouched.

# Chapter

Regular prose paragraph that must remain untouched.

```python
# This Python comment must NOT be modified
print("hello")
```

### Subsection

## 5. Visual Mode Promotion of Plain Lines

Select the three plain lines below in Visual Line mode (`V`) and press `2<Leader>h`:
- All non-blank lines become `## ...` headings.

First plain heading
Second plain heading

Third plain heading
