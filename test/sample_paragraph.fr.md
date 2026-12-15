# Suite de tests : bascule des paragraphes (monoligne ↔ multi-lignes)

Utilisez ce fichier pour tester `autoload/prose_markdown/paragraph.vim` (`<Leader>p`, `:MdParaToggle`).

## 1. Bascule multi-lignes ↔ monoligne et suivi exact du curseur

Placez le curseur sur le `é` d'`élégant` à la 3e ligne ci-dessous, appuyez deux fois sur `<Leader>p` (ou `<Leader>p` puis `60<Leader>p`) :
- Le 1er appui soude en une ligne unique **sans double-espace** après les points (`Phrase un. Phrase deux.`), même avec `'joinspaces'` actif, sans replier le paragraphe ni les sections en dessous.
- Le 2e appui redécoupe en plusieurs lignes.
- Le curseur reste exactement sur le `é` d'`élégant` dans les deux sens.

Première phrase qui se termine par un point.
Deuxième phrase qui se termine par un point d'interrogation ?
Troisième ligne contenant le mot élégant et du code inline `a  b` dont
la double espace interne doit rester intacte lors de la soudure et du découpage.

## 2. Découpage monoligne et espaces insécables françaises

Appuyez sur `50<Leader>p` (ou `<Leader>p`) sur le paragraphe ci-dessous :
- Les espaces insécables françaises (`« guillemets »`, `remarque :`) ne doivent jamais être coupées en fin de ligne.

Voici un paragraphe monoligne contenant des « guillemets » et une remarque : la ponctuation haute reste toujours soudée au mot précédent sans jamais se retrouver orpheline en début de ligne.

## 3. Citations et éléments de liste (retrait suspendu)

Testez `<Leader>p` et `60<Leader>p` dans la citation et dans chaque élément de liste ci-dessous :
- Les citations conservent leur préfixe `> ` sans fusionner à travers une ligne `>` vide.
- Les éléments de liste s'enroulent avec un retrait suspendu propre et ne fusionnent jamais deux puces.

> Premier paragraphe de citation réparti sur plusieurs lignes
> qui doit se souder et se découper proprement tout en
> conservant le préfixe de citation sur chaque ligne.
>
> Deuxième paragraphe de citation séparé par une ligne de citation vide.

- Premier élément de liste dont la description s'étend sur
  plusieurs lignes avec retrait suspendu et qui doit
  rester séparé de l'élément suivant.
- Deuxième élément de liste pouvant être découpé ou soudé indépendamment sans affecter le premier.

## 4. Mode Visuel et commande sur plage (`:%MdParaToggle`)

Sélectionnez depuis le titre ci-dessous jusqu'à la fin du fichier en mode Visuel ligne (`V`) puis appuyez deux fois sur `<Leader>p` :
- Les titres, blocs de code clôturés et tableaux pipe doivent rester intacts.

### Titre intouché

```python
# Les lignes d'un bloc de code ne doivent
# jamais être soudées ni découpées
```

| Col A     | Col B     |
| :-------- | :-------- |
| Cellule 1 | Cellule 2 |

Dernier paragraphe tout à la fin du fichier
sur deux lignes pour vérifier le bord de buffer.
