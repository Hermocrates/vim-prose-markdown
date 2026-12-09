# vim-prose-markdown

*[English version](README.md)*

Un plugin Vim léger, écrit en Vimscript pur, conçu pour l'écriture longue et littéraire en Markdown sous Vim.

## Licence

Licence MIT (voir `LICENSE`).

## Fonctionnalités

- **Pliage structurel rapide en $O(n)$** : replie automatiquement les titres (`#`–`######`), les blocs de code clôturés (` ``` ` / `~~~`), les sous-listes imbriquées et les longs paragraphes sur une seule ligne logique, sans dépendance externe.
- **Persistance des plis résistante aux éditions externes** : enregistre les signatures des plis ouverts (titre complet ou 5 premiers mots d'un paragraphe) dans `.view/<fichier>.folds` au lieu de numéros de ligne fragiles — votre vue est préservée même après édition sur mobile ou dans un autre éditeur.
- **Affichage épuré des plis aligné à droite** : aligne le texte de la ligne repliée à gauche avec un badge `[lignes, niveau]` aligné à droite (localisation `fr` et `en` intégrée).
- **Recalcul en direct** : réaligne automatiquement les plis lors des modifications structurelles ou via `:MdFoldRefresh`.
- **Formatage et bascule (*toggle*) inline intelligents** : encadre ou désencadre les mots composés (ex. `cloche-pied`, `config.yaml`, `std::vector`) et les sélections visuelles (mono-ligne ou multi-lignes) sans modifier `iskeyword` ni écraser le registre par défaut `"`, tout en conservant la position exacte du curseur.

## Installation (Vundle)

```vim
Plugin 'hermocrates/vim-prose-markdown.git'
```
Lancez ensuite `:PluginInstall`.

## Configuration

### Pliage structurel

```vim
" Activer/désactiver le pliage automatique (défaut : 1)
let g:prose_markdown_fold_enabled = 1

" Conserver l'état des plis ouverts entre les sessions (défaut : 1)
let g:prose_markdown_fold_persist = 1

" Sous-répertoire local pour les fichiers .folds (défaut : '.view')
let g:prose_markdown_fold_dir = '.view'

" Langue du badge de pliage : 'fr' ou 'en' (défaut : détectée depuis v:lang)
let g:prose_markdown_lang = 'fr'
```

### Formatage et bascule inline

```vim
" Activer/désactiver les raccourcis de formatage dans les buffers Markdown (défaut : 1)
let g:prose_markdown_wrap_enabled = 1

" Connecteurs internes liant les mots composés (défaut : '-_.:')
" Les connecteurs ne sont reconnus qu'entre deux caractères de mot, jamais en fin de mot
" (ex. 'cloche-pied.' devient '**cloche-pied**.').
let g:prose_markdown_word_connectors = '-_.:'

" Surcharger les formats/raccourcis par défaut ou en ajouter (défaut : {})
let g:prose_markdown_wrap_formats = {}
```

#### Formats et raccourcis par défaut

Par défaut, les raccourcis sont actifs en modes **Normal** et **Visuel** (`lhs`). Les raccourcis en mode **Insertion** (`ilhs`) sont désactivés par défaut (`''`) afin d'éviter tout déclenchement involontaire pendant la frappe.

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

`g:prose_markdown_wrap_formats` est **fusionné** avec les réglages par défaut — il suffit de déclarer uniquement les clés que vous souhaitez modifier :

- **Changer un raccourci** : redéfinissez `lhs` et/ou `ilhs`.
- **Désactiver un raccourci par défaut** : affectez `''` à `lhs` (ou `ilhs`).
- **Ajouter un format personnalisé** : créez une nouvelle entrée avec `open`, `close`, `lhs` et `ilhs`.

Exemple dans `~/.vim/vimrc` :

```vim
let g:prose_markdown_wrap_formats = {
      \ 'bold':       {'lhs': '<Esc>b', 'ilhs': '<Esc>b'},
      \ 'italic':     {'lhs': '<Esc>i', 'ilhs': '<Esc>i'},
      \ 'guillemets': {'lhs': '«»', 'ilhs': '«»'},
      \ 'math_block': {'lhs': ''},
      \ 'kbd':        {'open': '<kbd>', 'close': '</kbd>', 'lhs': '<Leader>K', 'ilhs': ''},
      \ }
```

## Feuille de route

- Pliage des blocs de citation (`>`)
- Navigation par ligne visuelle et aides à la typographie française
- Détection des répétitions et recherche locale de synonymes MyThes