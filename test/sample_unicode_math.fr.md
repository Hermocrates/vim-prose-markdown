# Suite de tests : saisie mathématique Unicode prédictive

Utilisez ce fichier pour tester `autoload/prose_markdown/math_unicode.vim` en mode Insertion.

## 1. Activation du mode et statut

1. Appuyez sur `<Leader>m` en mode Normal (ou `<C-g>m` en mode Insertion).
   - Attendu : `-- MATH UNICODE MODE ON --` s'affiche dans la ligne de commande.
2. Exécutez `:echo prose_markdown#math_unicode#statusline()`.
   - Attendu : `[MATH]`.
3. Appuyez de nouveau sur `<Leader>m` pour vérifier la désactivation, puis réactivez le mode pour les tests suivants.
   - Attendu : `-- MATH UNICODE MODE OFF --`, puis `-- MATH UNICODE MODE ON --`.

## 2. Formule de référence (saisie inline compacte)

Passez en mode Insertion sur la ligne `Résultat :` ci-dessous et tapez :
`pou<Tab>ep<Tab>pos<Tab>, pou<Tab>x ap<Tab>R<Tab>, il<Tab><CR>y ap<Tab>Z<Tab> te<Tab>`

- Attendu : `∀ε>0, ∀x∈ℝ, ∃y∈ℤ :`

Résultat : 

## 3. Règle sur 1 lettre (ensembles vs variables)

Vérifiez que les lettres majuscules d'ensembles se déclenchent dès **1 caractère**, tandis que les variables minuscules isolées n'ouvrent **pas** le popup :

1. Tapez `x`, `y`, `n` séparés par des espaces.
   - Attendu : aucun popup ne s'ouvre ; `x y n` reste intact.
2. Tapez `N<Tab>`, `Z<Tab>`, `Q<Tab>`, `R<Tab>`, `C<Tab>`, `P<Tab>`, `K<Tab>` séparés par des espaces.
   - Attendu : `ℕ ℤ ℚ ℝ ℂ ℙ 𝕂`

Résultat : 

## 4. Navigation dans un popup à choix multiples (`<Tab>`, `<S-Tab>`, `<CR>`)

1. Tapez `il` (plusieurs choix : `∃`, `∃!`, `∄`).
   - Appuyez deux fois sur `<Tab>` pour sélectionner `∃!`, puis validez avec `<CR>`.
   - Attendu : `∃!` (sans insérer de retour à la ligne).
2. Tapez `il`, appuyez trois fois sur `<Tab>`, puis une fois sur `<S-Tab>`, puis `<CR>`.
   - Attendu : `∃!` (confirme le retour en arrière avec `<S-Tab>`).

Résultat : 

## 5. Lettres grecques (sensibles à la casse) et hébraïques

1. Tapez `alpha<Tab> beta<Tab> sigma<Tab> omega<Tab>` (minuscules).
   - Attendu : `α β σ ω`
2. Tapez `Delta<Tab> Sigma<Tab> Omega<Tab>` (majuscule initiale).
   - Attendu : `Δ Σ Ω`
3. Tapez `aleph<Tab> beth<Tab>`.
   - Attendu : `ℵ ℶ`

Résultat : 

## 6. Tolérance aux accents et locutions multi-mots

Vérifiez qu'une saisie avec ou sans accent correspond au même déclencheur :

1. Tapez `integrale<Tab>` puis `intégrale<Tab>`.
   - Attendu : `∫` puis `∫`
2. Tapez `derivee partielle<Tab>` puis `dérivée partielle<Tab>`.
   - Attendu : `∂` puis `∂`
3. Tapez `racine cubique<Tab>` puis `inferieur ou egal<Tab>`.
   - Attendu : `∛` puis `≤`

Résultat : 

## 7. Opérateurs et calcul vectoriel

1. Tapez `a fois<Tab> b`, `u point<Tab> v` et `f rond<Tab> g`.
   - Attendu : `a × b`, `u ⋅ v`, `f ∘ g`
2. Tapez `grad<Tab> div<Tab> rot<Tab><CR> rot x<Tab> laplacien<Tab>`.
   - Attendu : `∇ ∇⋅ ∇∧ ∇× ∆`

Résultat : 

## 8. Fermeture automatique du popup et sortie propre du mode

1. En mode Maths actif, tapez un mot courant commençant comme un déclencheur puis divergeant, par exemple `pourquoi`.
   - Attendu : le popup s'ouvre à `po`, se filtre à `pou`, puis se referme proprement à `pourq` sans modifier `pourquoi`.
2. Appuyez sur `<C-g>m` en mode Insertion pour désactiver le mode Maths.
   - Appuyez sur `<Tab>` et `<CR>` : les deux touches retrouvent leur comportement normal, et taper `R` ou `pou` n'ouvre plus aucun popup.

Résultat : 