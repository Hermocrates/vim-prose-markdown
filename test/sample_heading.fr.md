# Suite de tests : gestion des niveaux de titres

Utilisez ce fichier pour tester `autoload/prose_markdown/heading.vim` en modes Normal, Insertion et Visuel.

## 1. Profondeur incrémentale et répétition transitoire (`<Leader>h` / `<Leader>H`)

Placez le curseur sur le mot `Titre` ci-dessous et tapez `<Leader>hhhH` (sans retaper `<Leader>`) :
- `<Leader>h` : `# Exemple de Titre` (le curseur reste sur `T`, le sous-mode répétable s'ouvre)
- `h` : `## Exemple de Titre`
- `h` : `### Exemple de Titre`
- `H` : revient en arrière à `## Exemple de Titre`
- Appuyez sur `0` pour effacer, `3` pour passer en `###`, ou n'importe quelle touche de navigation/édition (`<Down>`, `A`, `o`, `<Esc>`) pour sortir directement.

Exemple de Titre

## 2. Niveau direct et bascule (`[count]<Leader>h` / `[count]<Leader>H`)

- Sur la ligne ci-dessous, appuyez sur `2<Leader>h` -> `## Niveau direct`.
- Appuyez sur `3<Leader>h` -> `### Niveau direct` (remplacement propre, jamais `### ##`).
- Appuyez de nouveau sur `3<Leader>h` -> `Niveau direct` (bascule vers du texte normal).
- Appuyez sur `4<Leader>h` puis `2<Leader>H` -> `## Niveau direct`.

Niveau direct

## 3. Mode Insertion (`<C-g>h` / `<C-g>H`)

- Appuyez sur `A` en fin de ligne ci-dessous, déclenchez `<C-g>h` deux fois, puis continuez à taper : le curseur reste en fin de ligne en mode Insertion.
- Ouvrez une ligne vide (`o`), déclenchez `<C-g>h` deux fois, puis tapez `Nouvelle section` -> `## Nouvelle section`.

Frappe en fin de ligne

## 4. Décalage de section en mode Visuel (respect des blocs de code)

Sélectionnez tout le bloc ci-dessous (de `# Chapitre` jusqu'à `### Sous-section`) en mode Visuel ligne (`V`) et appuyez sur `<Leader>h` puis `<Leader>H` :
- Les titres se décalent ensemble (`#` <-> `##`, `###` <-> `####`).
- Le paragraphe normal et le commentaire `#` dans le bloc de code restent intacts.

# Chapitre

Paragraphe de prose normal qui doit rester intact.

```python
# Ce commentaire Python ne doit PAS être modifié
print("bonjour")
```

### Sous-section

## 5. Promotion de lignes simples en mode Visuel

Sélectionnez les trois lignes simples ci-dessous en mode Visuel ligne (`V`) et appuyez sur `2<Leader>h` :
- Toutes les lignes non vides deviennent des titres `## ...`.

Premier titre brut
Deuxième titre brut

Troisième titre brut
