# Inline Wrap & Toggle Test Suite

Use this file to test `autoload/prose_markdown/wrap.vim` across Normal, Insert, and Visual modes.

## 1. Simple Words & Cursor Position

Place the cursor on the letter `o` in `word` below, trigger `bold` twice:
- First trigger: `**word**` (cursor must stay on `o`).
- Second trigger: `word` (cursor must stay on `o`).

Sample: This is a simple word inside a sentence.

## 2. Compound Words & Internal Connectors (`-_.:`)

Trigger `bold` on any part of each token below. Internal connectors must be included, while trailing punctuation must be excluded:

- Hyphenated (French): cloche-pied. -> expected: **cloche-pied**.
- Underscore: snake_case_var, -> expected: **snake_case_var**,
- Dot (filename): config.yaml; -> expected: **config.yaml**;
- Colon (namespace/time): std::vector and 12:30! -> expected: **std::vector** and **12:30**!

## 3. Delimiter Parity Guard (`*` vs `**`, `$` vs `$$`)  - Place cursor on `nested` in **nested** and trigger `italic` -> `***nested***`. - Trigger `italic` again -> must unwrap back to `**nested**` (not break bold). - Place cursor on `x` in $$x$$ and trigger `math` -> `$$$x$$$`, then again -> `$$x$$`.

Sample: **nested** and $$x$$

## 4. Insert Mode Behavior

- Enter Insert mode at the very end of `typing` (right after `g`), trigger `bold`:
  cursor must land right after the closing `**` so you can keep typing.
- Enter Insert mode in the middle of `middle` (on `d`), trigger `italic`:
  cursor must stay on `d`.

Sample: typing and middle

## 5. Visual Mode (Single-Line & Multi-Line)

- Select `several words here` in Visual mode, trigger `guillemets` -> `« several words here »`.
- Re-select either the inner text (`several words here`) OR the full wrapped string (`« several words here »`) and trigger `guillemets` again -> must unwrap cleanly.
- Select both lines of the two-line block below and trigger `comment` twice:

First line of a multi-line visual selection
Second line of a multi-line visual selection

## 6. Default Register Preservation

1. Yank the word `KEEPME` with `yiw`.
2. Wrap `target` with `bold` in Normal mode and `selection` in Visual mode.
3. Press `p`: it must still paste `KEEPME`.

Sample: KEEPME target selection