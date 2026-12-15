# vim-prose-markdown

*[English version](README.md)*

Une extension Vim légère, écrite en Vimscript pur, conçue pour l'écriture longue, technique et littéraire en Markdown sous Vim.

## Licence

Licence MIT (voir `LICENSE`).

## Fonctionnalités

- **Pliage structurel rapide en $O(n)$** : replie automatiquement les titres (`#`–`######`), les blocs de code clôturés (` ``` ` / `~~~`), les sous-listes imbriquées, les blocs de citation multi-lignes (`>`), les tableaux pipe (`|`), les longs paragraphes d'une seule ligne logique, et en option les paragraphes multi-lignes, sans dépendance externe.
- **Persistance des plis résiliente aux éditions externes** : enregistre les signatures des plis ouverts (intitulé complet des titres ou 5 premiers mots d'un paragraphe) dans `.view/<fichier>.folds` plutôt que des numéros de ligne fragiles — votre vue est préservée même après une édition sur mobile ou via un éditeur externe.
- **Affichage épuré aligné à droite** : ferre le texte de la ligne repliée tout à gauche avec un badge `[lignes, niveau]` aligné à droite (localisation `fr` et `en`).
- **Recalcul dynamique** : réaligne automatiquement les plis lors des modifications structurelles ou via `:MdFoldRefresh`.
- **Formatage et bascule (*toggle*) inline intelligents** : encadre ou désencadre les mots composés (ex. `cloche-pied`, `config.yaml`, `std::vector`) et les sélections visuelles (mono-ligne ou multi-lignes) sans modifier `iskeyword` ni écraser le registre par défaut `"`, tout en conservant la position exacte du curseur.
- **Mode de saisie mathématique Unicode prédictive** : mode basculable par buffer (`:MdMathToggle`) qui convertit des mots et locutions mathématiques en français en symboles Unicode (`∀`, `∃`, `∈`, `ℝ`, `∇⋅`, lettres grecques et hébraïques, opérateurs, relations) via un menu prédictif non intrusif, avec validation instantanée par `<Tab>` et suppression automatique de l'espace précédent pour les opérateurs binaires et suffixes.
- **Navigation par ligne visuelle** : raccourcis locaux au buffer pour `<Up>`, `<Down>`, `<Home>` et `<End>` permettant de naviguer par lignes visuelles (`gk`, `gj`, `g0`, `g$`) en modes Normal, Visuel et Insertion (tout en préservant la navigation dans le menu prédictif lorsqu'il est ouvert), tandis que `Meta/Alt` (`<M-Up>`, `<M-Down>`, `<M-Home>`, `<M-End>`) conserve la navigation par lignes réelles (`k`, `j`, `0`, `$`).
- **Alignement et troncature visuelle des tableaux Markdown** : bascule en un raccourci (`<Leader>t`) entre forme alignée et forme condensée en respectant les alignements GFM (gauche, droite, centré), les largeurs Unicode et la largeur de la fenêtre — les cellules trop chargées sont tronquées visuellement avec un triangle rouge `▸`/`◂` (sans jamais altérer le fichier Markdown), parcourables cellule par cellule avec `<Tab>`/`<S-Tab>` (en préservant les raccourcis `.vimrc` hors tableau), et affichables en entier à la demande dans un popup flottant via `<Leader>c` (fermé par `<Esc>`, `<Leader>c` ou en quittant la cellule).
- **Gestion ergonomique des niveaux de titres** : ajuste les niveaux de titres Markdown (`#`–`######`) avec `<Leader>h` / `<Leader>H` (et `<C-g>h` / `<C-g>H` en mode Insertion) tout en conservant la position du curseur et le mode Insertion — prend en charge un sous-mode répétable transitoire (`<Leader>hhhH`, `1`–`6`, `0` sans retaper `<Leader>`, toute autre touche sortant et s'exécutant normalement), l'accès direct/bascule par `[count]` (`1<Leader>h`–`6<Leader>h`) ainsi que le décalage de toute une section en mode Visuel (en ignorant la prose et les commentaires `#` dans les blocs de code clôturés).
- **Bascule intelligente des paragraphes (monoligne ↔ multi-lignes)** : bascule en un raccourci (`<Leader>p` / `:MdParaToggle`, avec largeur `[count]` optionnelle) entre paragraphes monolignes et paragraphes multi-lignes sans double-espaces dus à `'joinspaces'` ni écrasement des registres — conserve la position exacte du curseur au caractère près, respecte les espaces insécables françaises (`\u00a0`, `\u202f`) et le code inline, gère les citations (`>`) et éléments de liste avec retrait suspendu, et ignore titres, tableaux et blocs de code clôturés.

## Installation (Vundle)

```vim
Plugin 'hermocrates/vim-prose-markdown'
```

Puis exécutez `:PluginInstall`.

## Commandes

| Commande | Description |
| :--- | :--- |
| `:MdFoldRefresh` | Recalcule immédiatement l'arbre des plis du buffer tout en préservant les plis actuellement ouverts. |
| `:MdMathToggle` | Active ou désactive le mode de saisie mathématique Unicode prédictive dans le buffer courant. |
| `:MdMathOn` | Active le mode de saisie mathématique Unicode prédictive dans le buffer courant. |
| `:MdMathOff` | Désactive le mode de saisie mathématique Unicode prédictive dans le buffer courant. |
| `:MdTableToggle` | Bascule le tableau Markdown sous le curseur entre forme alignée et forme condensée. |
| `:MdTableAlign` | Aligne le tableau Markdown sous le curseur (avec troncature visuelle si nécessaire). |
| `:MdTableCompact` | Convertit le tableau Markdown sous le curseur en forme condensée. |
| `:MdTableCellToggle` | Affiche ou masque un popup flottant contenant le texte complet de la cellule courante (`<Esc>` ou quitter la cellule le ferme). |
| `:MdTableNextCell` | Passe au début de la cellule suivante du tableau en mode Normal (saute la ligne séparatrice). |
| `:MdTablePrevCell` | Revient au début de la cellule précédente du tableau en mode Normal (saute la ligne séparatrice). |
| `:[range]MdParaToggle [largeur]` | Bascule le paragraphe Markdown courant (ou chaque paragraphe dans `[range]`, ex. `:%MdParaToggle`) entre forme monoligne et forme multi-lignes. Préciser `[largeur]` découpe/reforme explicitement à `[largeur]` colonnes. |

## Configuration

### 1. Pliage structurel

```vim
" Active/désactive le pliage (défaut : 1)
let g:prose_markdown_fold_enabled = 1

" Conserve l'état des plis ouverts entre les sessions (défaut : 1)
let g:prose_markdown_fold_persist = 1

" Sous-répertoire local pour les fichiers .folds (défaut : '.view')
let g:prose_markdown_fold_dir = '.view'

" Nombre de premiers mots utilisés comme signature d'un pli : N > 0 = N premiers mots, 0 = ligne complète (défaut : 5)
let g:prose_markdown_fold_sig_words = 5

" Replie les paragraphes multi-lignes (2+ lignes consécutives, défaut : 0)
let g:prose_markdown_fold_multiline_paragraphs = 0

" Langue du badge de pliage : 'fr' ou 'en' (défaut : détectée depuis v:lang)
let g:prose_markdown_lang = 'fr'
```

*(Pourquoi `g:prose_markdown_fold_multiline_paragraphs` est désactivé par défaut : `vim-prose-markdown` est conçu pour rédiger chaque paragraphe d'un seul tenant sur une ligne logique (avec retour à la ligne visuel), ce qui facilite grandement le suivi des modifications et des diffs — une retouche au milieu d'un paragraphe ne décale pas toutes les lignes suivantes. Activez cette option si vous éditez des fichiers Markdown découpés manuellement en paragraphes multi-lignes.)*

### 2. Formatage et bascule inline

```vim
" Active/désactive les raccourcis de formatage inline dans les buffers Markdown (défaut : 1)
let g:prose_markdown_wrap_enabled = 1

" Connecteurs internes liant les mots composés (défaut : '-_.:')
" Les connecteurs ne sont reconnus qu'entre deux caractères de mot, jamais en fin de mot
" (ex. 'cloche-pied.' devient '**cloche-pied**.').
let g:prose_markdown_word_connectors = '-_.:'

" Surcharge les formats/raccourcis par défaut ou en définit de nouveaux (défaut : {})
let g:prose_markdown_wrap_formats = {}
```

#### Formats et raccourcis par défaut

Par défaut, les raccourcis sont actifs en modes **Normal** et **Visuel** (`lhs`). Les raccourcis en mode Insertion (`ilhs`) sont désactivés par défaut (`''`) pour éviter tout déclenchement intempestif pendant la frappe.

| Nom du format | `open` | `close` | `lhs` par défaut (Normal / Visuel) | `ilhs` par défaut (Insertion) |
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

#### Surcharger les formats et raccourcis

`g:prose_markdown_wrap_formats` est **fusionné** avec les réglages par défaut — il suffit de déclarer les clés à modifier :

- **Modifier un raccourci** : redéfinissez `lhs` et/ou `ilhs`.
- **Désactiver un raccourci par défaut** : affectez `''` à `lhs` (ou `ilhs`).
- **Ajouter un format personnalisé** : définissez une nouvelle entrée avec `open`, `close`, `lhs` et `ilhs`.

```vim
let g:prose_markdown_wrap_formats = {
      \ 'bold':       {'lhs': '<Esc>b', 'ilhs': '<Esc>b'},
      \ 'italic':     {'lhs': '<Esc>i', 'ilhs': '<Esc>i'},
      \ 'guillemets': {'lhs': '«»', 'ilhs': '«»'},
      \ 'math':       {'lhs': '<Leader>$'},
      \ 'math_block': {'lhs': ''},
      \ 'kbd':        {'open': '<kbd>', 'close': '</kbd>', 'lhs': '<Leader>K', 'ilhs': ''},
      \ }
```

### 3. Mode de saisie mathématique Unicode prédictive

```vim
" Active/désactive le mode mathématique Unicode dans les buffers Markdown (défaut : 1)
let g:prose_markdown_math_enabled = 1

" Raccourci de bascule en mode Normal (défaut : '<Leader>m' ; '' pour désactiver)
let g:prose_markdown_math_toggle_key = '<Leader>m'

" Raccourci de bascule en mode Insertion (défaut : '<C-g>m' ; '' pour désactiver)
let g:prose_markdown_math_toggle_ikey = '<C-g>m'

" Ajoute, surcharge ou désactive des déclencheurs de symboles (défaut : {})
let g:prose_markdown_math_symbols = {}
```

*(Remarque : par défaut, `g:prose_markdown_math_toggle_key` utilise aussi `<Leader>m` en mode Normal. Si vous utilisez conjointement le formatage inline `$...$` et le mode mathématique Unicode, modifiez l'un des deux — par exemple `let g:prose_markdown_math_toggle_key = '<Leader>u'` ou `'math': {'lhs': '<Leader>$'}`.)*

#### Fonctionnement du popup prédictif

- **Seuils de déclenchement** :
  - Les majuscules isolées des ensembles (`R`, `Z`, `N`, `Q`, `C`, `P`, `K`) déclenchent le popup dès **1 caractère** (`ℝ`, `ℤ`, `ℕ`, `ℚ`, `ℂ`, `ℙ`, `𝕂`).
  - Tous les autres déclencheurs (mots en minuscule, lettres grecques capitales comme `Sigma` → `Σ`, locutions multi-mots jusqu'à 4 mots comme `il existe un unique` → `∃!`) s'activent à partir de **2 caractères**. Les variables minuscules isolées (`x`, `y`, `n`) n'ouvrent jamais le popup.
  - Les accents français sont normalisés automatiquement (`integrale` et `intégrale` proposent tous deux `∫`).
- **Navigation dans le popup (lorsque le mode est actif)** :
  - `<Tab>` : valide et insère immédiatement le symbole s'il ne reste qu'**une seule correspondance** ; sinon fait défiler les propositions vers le bas.
  - `<S-Tab>` : fait défiler les propositions vers le haut.
  - `<CR>` : valide la proposition sélectionnée sans insérer de saut de ligne.
- **Gestion automatique des espaces (`tight_left`)** :
  - Les opérateurs binaires, relations, symboles d'appartenance et suffixes (`∈`, `∉`, `⊂`, `×`, `⋅`, `∘`, `>0`, `≤`, `≥`, `≠`, `→`, `↦`, `′`, etc.) suppriment automatiquement l'espace séparateur après une opérande à gauche lors de la validation (ex. `x` + `dans` + `<Tab>` donne `x∈` ; `ε` + `positif` + `<Tab>` donne `ε>0`).
  - Les symboles préfixes (`∀`, `∃`, `:`, lettres grecques, `∫`, `∇`, etc.) conservent l'espace précédent.

#### Personnaliser les symboles (`g:prose_markdown_math_symbols`)

`g:prose_markdown_math_symbols` est fusionné avec le dictionnaire intégré :

- **Modifier un symbole existant** : associez son déclencheur à une chaîne ou un dictionnaire (`{'word': ..., 'menu': ..., 'tight_left': 0|1}`).
- **Désactiver un déclencheur par défaut** : associez-le à `''`.
- **Ajouter un déclencheur personnalisé** : créez une nouvelle entrée avec une chaîne ou un dictionnaire.

```vim
let g:prose_markdown_math_symbols = {
      \ 'positif': '≥0',
      \ 'et':      '',
      \ 'dans':    {'word': '∈', 'tight_left': 0},
      \ 'hbar':    {'word': 'ℏ', 'menu': '[phys]', 'tight_left': 0},
      \ }
```

#### Intégration dans la barre d'état (`statusline`)

Appelez `prose_markdown#math_unicode#statusline()` dans votre option `'statusline'` pour afficher `[MATH]` lorsque le mode est actif dans le buffer courant :

```vim
set statusline+=%{prose_markdown#math_unicode#statusline()}
```

### 4. Navigation par ligne visuelle

```vim
" Active/désactive la navigation par ligne visuelle dans les buffers Markdown (défaut : 1)
let g:prose_markdown_nav_enabled = 1

" Configure localement l'affichage des paragraphes : wrap, linebreak, nolist, display+=lastline (défaut : 1)
let g:prose_markdown_nav_wrap_options = 1
```

#### Raccourcis clavier (modes Normal, Visuel et Insertion)

| Touche | Action | Modes |
| :--- | :--- | :--- |
| `<Up>` / `<Down>` | Monter / descendre d'une ligne **visuelle** (`gk` / `gj` ; parcourt le menu de complétion s'il est ouvert en mode Insertion) | Normal, Visuel, Insertion |
| `<Home>` / `<End>` | Début / fin de ligne **visuelle** (`g0` / `g$`) | Normal, Visuel, Insertion |
| `<M-Up>` / `<M-Down>` | Monter / descendre d'une ligne **réelle** (`k` / `j`) | Normal, Visuel, Insertion |
| `<M-Home>` / `<M-End>` | Début / fin de ligne **réelle** (`0` / `$`) | Normal, Visuel, Insertion |

### 5. Alignement et troncature visuelle des tableaux

```vim
" Active/désactive les outils de tableaux Markdown (défaut : 1)
let g:prose_markdown_table_enabled = 1

" Raccourci de bascule en mode Normal (défaut : '<Leader>t' ; '' pour désactiver)
let g:prose_markdown_table_toggle_key = '<Leader>t'

" Raccourci de bascule du popup de cellule en mode Normal dans un tableau (défaut : '<Leader>c' ; '' pour désactiver)
" Hors tableau, délègue automatiquement au raccourci préexistant (ex. code inline).
let g:prose_markdown_table_cell_key = '<Leader>c'

" Navigation cellule par cellule en mode Normal dans un tableau (défaut : '<Tab>' / '<S-Tab>' ; '' pour désactiver)
" Hors tableau (ou sur tableau replié), préserve automatiquement vos raccourcis .vimrc existants.
let g:prose_markdown_table_next_cell_key = '<Tab>'
let g:prose_markdown_table_prev_cell_key = '<S-Tab>'

" Style condensé : 0 = ultra-condensé ('|a|b|'), 1 = espacé ('| a | b |') (défaut : 0)
let g:prose_markdown_table_compact_spaces = 0

" Largeur max d'affichage d'un tableau aligné : 0 = largeur fenêtre, >0 = explicite, -1 = illimitée (défaut : 0)
let g:prose_markdown_table_max_width = 0

" Indicateurs de troncature visuelle pour les cellules débordantes (défaut : '▸' / '◂')
let g:prose_markdown_table_truncate_right_char = '▸'
let g:prose_markdown_table_truncate_left_char  = '◂'

" Passe temporairement en 'nowrap' lorsque le curseur est dans un tableau aligné large afin que Conceal tienne sur 1 ligne par rangée (défaut : 1)
let g:prose_markdown_table_auto_nowrap = 1

" Active une coloration syntaxique légère en O(n) pour les tableaux Markdown (défaut : 0)
let g:prose_markdown_table_syntax_enabled = 0
```

- **Troncature visuelle sans perte (100 % GFM)** : lorsqu'un tableau aligné dépasse la largeur disponible, les colonnes courtes conservent leur largeur naturelle et l'espace restant est réparti entre les colonnes larges. L'excédent est masqué visuellement via `Conceal` + texte virtuel (`ProseMarkdownTableTruncate`, rouge par défaut) sans jamais modifier le texte réel du fichier. L'entrée en mode Insertion révèle automatiquement le texte brut pour l'édition.
- **Aperçu à la demande et navigation par cellule** : appuyez sur `<Leader>c` dans un tableau pour afficher/masquer le contenu complet de la cellule courante dans un popup flottant (fermable par `<Esc>`, `<Leader>c`, ou en quittant la cellule). Utilisez `<Tab>` / `<S-Tab>` en mode Normal pour sauter de cellule en cellule ; hors tableau, vos mappings `.vimrc` / plugin existants sur `<Tab>`, `<S-Tab>` et `<Leader>c` sont préservés automatiquement. (`balloonexpr` reste également branché pour le survol souris lorsque `balloonevalterm`/`ballooneval` est activé.)
- **Note sur la coloration syntaxique** : la coloration Markdown intégrée à Vim fonctionne sans ralentissement avec les tableaux alignés. Certains plugins syntaxiques tiers définissent une règle multi-lignes `markdownTableHeader` très coûteuse sur les séparateurs longs ; lorsqu'elle est détectée, `vim-prose-markdown` affiche un avertissement unique.

### 6. Gestion des niveaux de titres

```vim
" Active/désactive les raccourcis de niveaux de titres Markdown (défaut : 1)
let g:prose_markdown_heading_enabled = 1

" Raccourcis Normal/Visuel pour ajouter/retirer des '#' ('' pour désactiver)
let g:prose_markdown_heading_inc_key = '<Leader>h'
let g:prose_markdown_heading_dec_key = '<Leader>H'

" Raccourcis en mode Insertion pour ajouter/retirer des '#' ('' pour désactiver)
let g:prose_markdown_heading_inc_ikey = '<C-g>h'
let g:prose_markdown_heading_dec_ikey = '<C-g>H'

" Sous-mode répétable transitoire après <Leader>h / <Leader>H (défaut : 1)
" Enchaînez h/H (ou 1-6, 0) sans retaper <Leader> ; toute autre touche sort et s'exécute normalement.
let g:prose_markdown_heading_repeat = 1
```

#### Raccourcis clavier (modes Normal, Visuel et Insertion)

| Touche | Action | Modes |
| :--- | :--- | :--- |
| `<Leader>h` | Ajoute un `#` (`texte` → `# ` → `## ` … `###### `) et ouvre le sous-mode répétable (`h` : `+#`, `H` : `-#`, `1`–`6` : niveau, `0` : effacer). Avec `[count]` (`1<Leader>h`–`6<Leader>h`), fixe directement le niveau N ou revient en texte normal s'il est déjà au niveau N. | Normal, Visuel |
| `<Leader>H` | Retire un `#` (`### ` → `## ` → `# ` → texte normal) et ouvre le sous-mode répétable. Avec `[count]`, retire `[count]` `#`. | Normal, Visuel |
| `<C-g>h` / `<C-g>H` | Ajoute / retire un `#` sur la ligne courante sans quitter le mode Insertion ni déplacer le curseur hors du texte. | Insertion |

- **Sous-mode répétable transitoire** : appuyez une seule fois sur `<Leader>h`, puis enchaînez directement `h`, `H`, `1`–`6` ou `0` (ex. `<Leader>hhh` → `###`, `<Leader>hhhhH` → `###`). Appuyer sur `<Esc>`/`<CR>` ou **n'importe quelle autre touche** (`<Down>`, `o`, `A`, `i`, `:`, etc.) quitte immédiatement le sous-mode et exécute cette touche normalement. Affectez `let g:prose_markdown_heading_repeat = 0` pour le désactiver.
- **Mode Visuel intelligent** : lorsqu'une sélection visuelle contient déjà des titres, `<Leader>h` / `<Leader>H` ne décale que ces titres (en préservant les paragraphes normaux et les commentaires `#` dans les blocs de code clôturés, tout en mémorisant les lignes ciblées pendant la répétition afin qu'un retour arrière `H` puis `h` restaure les titres H1). Si la sélection ne contient aucun titre, `<Leader>h` (ou `[count]<Leader>h`) transforme les lignes non vides sélectionnées en titres.

### 7. Bascule des paragraphes (monoligne ↔ multi-lignes)

```vim
" Active/désactive la commande et le raccourci de bascule de paragraphe (défaut : 1)
let g:prose_markdown_para_enabled = 1

" Raccourci Normal/Visuel pour basculer entre monoligne et multi-lignes ('' pour désactiver)
let g:prose_markdown_para_toggle_key = '<Leader>p'

" Largeur cible pour le découpage : 0 = 'textwidth' du buffer (ou 80 si 0), >0 = colonnes explicites
let g:prose_markdown_para_width = 0
```

#### Raccourci clavier (modes Normal et Visuel)

| Touche | Action | Modes |
| :--- | :--- | :--- |
| `<Leader>p` | Bascule le paragraphe courant entre monoligne (soudé sans double-espaces `'joinspaces'`) et multi-lignes. En mode Visuel, soude tous les paragraphes si au moins un est multi-lignes, sinon les découpe tous. Accepte `[count]` pour imposer le découpage/reformatage à `[count]` colonnes (ex. `72<Leader>p`). | Normal, Visuel |

- **Curseur exact et typographie préservée** : conserve l'emplacement exact du curseur dans le texte lors des soudures et découpages, calcule les largeurs d'affichage UTF-8 (`strdisplaywidth`), ne coupe jamais sur les espaces insécables françaises (`\u00a0`, `\u202f`), préserve les segments de code inline (`` `...` ``) et ne touche ni au registre par défaut `"` ni à la recherche `/`.
- **Respect de la structure Markdown** : fonctionne sur les paragraphes simples, les citations (`>` reconduit sur chaque ligne) et les éléments de liste (`-`, `*`, `+`, `1.`, `- [ ]` avec retrait suspendu), sans jamais fusionner ni altérer les titres, blocs de code clôturés, tableaux pipe ou lignes horizontales.

## Feuille de route

- Aides à la typographie française
- Conversion en LaTeX de formules mathématiques Unicode
- Radar de répétitions et recherche locale de synonymes MyThes