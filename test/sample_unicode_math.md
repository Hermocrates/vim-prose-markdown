# Predictive Unicode Math Input Test Suite

Use this file to test `autoload/prose_markdown/math_unicode.vim` in Insert mode.

> **Note:** Default triggers are in French (e.g., `pour tout`, `il existe`, `integrale`) and can be customized or extended via `g:prose_markdown_math_symbols`.

## 1. Mode Activation & Status

1. Press `<Leader>m` in Normal mode (or `<C-g>m` in Insert mode).
   - Expected: `-- MATH UNICODE MODE ON --` appears in the command line.
2. Run `:echo prose_markdown#math_unicode#statusline()`.
   - Expected: `[MATH]`.
3. Press `<Leader>m` again to verify disabling, then re-enable it for the tests below.
   - Expected: `-- MATH UNICODE MODE OFF --`, then `-- MATH UNICODE MODE ON --`.

## 2. Reference Formula (Compact Inline Input)

Enter Insert mode on the `Result:` line below and type:
`pou<Tab>ep<Tab>pos<Tab>, pou<Tab>x ap<Tab>R<Tab>, il<Tab><CR>y ap<Tab>Z<Tab> te<Tab>`

- Expected: `∀ε>0, ∀x∈ℝ, ∃y∈ℤ :`

Result: 

## 3. Single-Letter Rules (Sets vs. Variables)

Verify that uppercase set letters trigger on **1 character**, while single lowercase variables do **not** open the popup:

1. Type `x`, `y`, `n` followed by spaces.
   - Expected: No popup opens; `x y n` is inserted unchanged.
2. Type `N<Tab>`, `Z<Tab>`, `Q<Tab>`, `R<Tab>`, `C<Tab>`, `P<Tab>`, `K<Tab>` separated by spaces.
   - Expected: `ℕ ℤ ℚ ℝ ℂ ℙ 𝕂`

Result: 

## 4. Multi-Match Popup Navigation (`<Tab>`, `<S-Tab>`, `<CR>`)

1. Type `il` (multiple matches: `∃`, `∃!`, `∄`).
   - Press `<Tab>` twice to highlight `∃!`, then press `<CR>` to confirm.
   - Expected: `∃!` (without inserting a newline).
2. Type `il`, press `<Tab>` three times, then `<S-Tab>` once, then `<CR>`.
   - Expected: `∃!` (confirms backwards navigation with `<S-Tab>`).

Result: 

## 5. Greek (Case-Sensitive) & Hebrew Letters

1. Type `alpha<Tab> beta<Tab> sigma<Tab> omega<Tab>` (lowercase).
   - Expected: `α β σ ω`
2. Type `Delta<Tab> Sigma<Tab> Omega<Tab>` (capitalized).
   - Expected: `Δ Σ Ω`
3. Type `aleph<Tab> beth<Tab>`.
   - Expected: `ℵ ℶ`

Result: 

## 6. French Accent Tolerance & Multi-Word Triggers

Verify that accented and unaccented input both match the same trigger:

1. Type `integrale<Tab>` and `intégrale<Tab>`.
   - Expected: `∫` and `∫`
2. Type `derivee partielle<Tab>` and `dérivée partielle<Tab>`.
   - Expected: `∂` and `∂`
3. Type `racine cubique<Tab>` and `inferieur ou egal<Tab>`.
   - Expected: `∛` and `≤`

Result: 

## 7. Operators & Vector Calculus

1. Type `a fois<Tab> b` and `u point<Tab> v` and `f rond<Tab> g`.
   - Expected: `a × b`, `u ⋅ v`, `f ∘ g`
2. Type `grad<Tab> div<Tab> rot<Tab><CR> rot x<Tab> laplacien<Tab>`.
   - Expected: `∇ ∇⋅ ∇∧ ∇× ∆`

Result: 

## 8. Popup Dismissal & Clean Mode Exit

1. While in Math mode, type a normal word that starts like a trigger but diverges, e.g. `pourquoi`.
   - Expected: Popup opens at `po`, narrows at `pou`, then closes cleanly at `pourq` without altering `pourquoi`.
2. Press `<C-g>m` in Insert mode to disable Math mode.
   - Press `<Tab>` and `<CR>`: both must behave normally (tab/indent and newline), and typing `R` or `pou` must no longer open any popup.

Result: 