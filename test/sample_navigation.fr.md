# Suite de tests : navigation par ligne visuelle

Utilisez ce fichier pour tester `autoload/prose_markdown/navigation.vim` en modes Normal, Visuel et Insertion.

## 1. Déplacements par lignes visuelles et réelles

Ceci est un long paragraphe Markdown rédigé sur une seule ligne logique afin qu'il se replie sur plusieurs lignes visuelles à l'écran. Placez le curseur au début de ce paragraphe et appuyez sur `<Down>` pour descendre d'une ligne visuelle à la fois, `<Up>` pour remonter, `<End>` pour atteindre la fin de la ligne visuelle courante, et `<Home>` pour revenir au début de la ligne visuelle courante.

Ceci est le second paragraphe logique, séparé par une ligne vide. Depuis le milieu du paragraphe précédent, appuyez sur `<M-Down>` (Alt+Bas) pour sauter directement à cette ligne logique, et `<M-Up>` (Alt+Haut) pour remonter. Utilisez `<M-Home>` (Alt+Début) et `<M-End>` (Alt+Fin) pour aller au véritable début et à la véritable fin de la ligne logique.

## 2. Sélection en mode Visuel

Sélectionnez du texte dans le paragraphe ci-dessus avec `v`, puis étendez la sélection par lignes visuelles avec `<Down>` / `<Up>` / `<Home>` / `<End>` et par lignes réelles avec `<M-Down>` / `<M-Up>` / `<M-Home>` / `<M-End>`.

## 3. Mode Insertion et compatibilité avec le popup prédictif

1. Passez en mode Insertion au milieu du premier long paragraphe et testez `<Up>`, `<Down>`, `<Home>`, `<End>` ainsi que `<M-Up>`, `<M-Down>`, `<M-Home>`, `<M-End>`.
2. Lancez `:MdMathOn`, passez en mode Insertion, tapez `inf` pour ouvrir le menu prédictif, et vérifiez que `<Down>` et `<Up>` parcourent bien les propositions du menu.
