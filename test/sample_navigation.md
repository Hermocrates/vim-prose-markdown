# Visual-Line Prose Navigation Test Suite

Use this file to test `autoload/prose_markdown/navigation.vim` across Normal, Visual, and Insert modes.

## 1. Visual-Line Vertical & Horizontal Motions

This is a single long Markdown paragraph written on one logical line so that it wraps across multiple visual lines on screen. Place the cursor at the beginning of this paragraph and press `<Down>` to move down one visual line at a time, `<Up>` to move back up, `<End>` to jump to the end of the current visual line, and `<Home>` to jump back to the beginning of the current visual line.

This is the second logical paragraph, separated by a blank line. From the middle of the paragraph above, press `<M-Down>` (Alt+Down) to jump straight to this logical line, and `<M-Up>` (Alt+Up) to jump back up. Use `<M-Home>` (Alt+Home) and `<M-End>` (Alt+End) to jump to the true start and end of the logical paragraph.

## 2. Visual Mode Selection

Select text inside the wrapped paragraph above using `v`, then extend the selection by visual lines with `<Down>` / `<Up>` / `<Home>` / `<End>` and by real lines with `<M-Down>` / `<M-Up>` / `<M-Home>` / `<M-End>`.

## 3. Insert Mode & Popup Compatibility

1. Enter Insert mode in the middle of the first long paragraph and test `<Up>`, `<Down>`, `<Home>`, `<End>`, as well as `<M-Up>`, `<M-Down>`, `<M-Home>`, `<M-End>`.
2. Run `:MdMathOn`, enter Insert mode, type `inf` so the predictive popup opens, and verify that `<Down>` and `<Up>` navigate the popup candidates instead of leaving the popup.
