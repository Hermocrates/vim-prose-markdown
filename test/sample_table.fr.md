# Suite de tests : alignement et troncature visuelle des tableaux

Utilisez ce fichier pour tester `autoload/prose_markdown/table.vim` avec `<Leader>t` (`:MdTableToggle`), `:MdTableAlign` et `:MdTableCompact`.

## 1. Alignements GFM de base et largeurs Unicode

Appuyez deux fois sur `<Leader>t` à l'intérieur du tableau ci-dessous :
- 1er appui : aligne toutes les colonnes selon gauche (`:---`), centré (`:---:`), droite (`---:`) et défaut (`---` → gauche), y compris avec accents français et symboles Unicode.
- 2e appui : repasse en forme ultra-condensée (`|a|b|`) par défaut (`g:prose_markdown_table_compact_spaces = 0`), tout en conservant les `:` d'alignement.

|élément|symbole|quantité|remarques|
|:---|:---:|---:|---|
|intégrale|∫|12|fonction continue|
|appartenance|∈|1024|x ∈ ℝ et `a | b`|
|échappement|α \| β|7|guillemets « français »|

## 2. Tableau large avec troncature visuelle (`▸` / `◂`) et popup flottant

Placez le curseur dans le tableau ci-dessous et appuyez sur `<Leader>t` :
- Les colonnes courtes (`ID`, `Code`) gardent leur largeur naturelle.
- Les colonnes larges (`Description`, `Détail aligné à droite`) se partagent l'espace disponible dans la fenêtre.
- Les cellules débordantes affichent un triangle rouge `▸` (gauche/centré) ou `◂` (droite) sans jamais modifier le texte du fichier.
- Parcourez le tableau cellule par cellule en mode Normal avec `<Tab>` et `<S-Tab>` (la ligne séparatrice est sautée automatiquement ; vos raccourcis `.vimrc` restent actifs hors tableau).
- Appuyez sur `<Leader>c` sur n'importe quelle cellule pour afficher/masquer son contenu complet dans un popup flottant ; fermez-le avec `<Esc>`, `<Leader>c`, ou en quittant la cellule.
- Passez en mode Insertion (`i`) : la troncature disparaît temporairement pour éditer le texte brut, puis revient en sortant (`<Esc>`).

|ID|code|description|détail aligné à droite|
|:---|:---:|---|---:|
|1|OK|Entrée courte|42|
|2|WARN|Ceci est une description volontairement très longue qui dépasse largement le budget de largeur de colonne dans un terminal classique afin de déclencher la troncature visuelle|Une remarque très longue alignée à droite qui est tronquée par la gauche avec un triangle rouge|
|3|ERR|Une autre explication détaillée comportant des caractères accentués (éèêàç) et des symboles mathématiques (∀ε>0, ∃δ>0) pour vérifier l'alignement multi-octets|1234567890|

## 3. Pliage des tableaux

Chaque tableau ci-dessus se replie également comme un bloc structurel unique (`zc` / `zo`), en incluant la 1re ligne vide suivante.
