# Documentation générale du projet

Ceci est un court paragraphe d'introduction qui tient sur une seule ligne visuelle et doit donc rester déplié.

Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed non risus. Suspendisse lectus tortor, dignissim sit amet, adipiscing nec, ultricies sed, dolor. Cras elementum ultrices diam. Maecenas ligula massa, varius a, semper congue, euismod non, mi. Proin porttitor, orci nec nonummy molestie, enim est eleifend mi, non fermentum diam nisl sit amet erat.

## Architecture et composants

* Premier élément d'une liste plate (doit rester déplié)
* Deuxième élément d'une liste plate
* Troisième élément d'une liste plate

### Hiérarchie de listes imbriquées

* Élément parent de niveau 1 (doit être repliable)
  * Sous-élément enfant de niveau 2a
  * Sous-élément enfant de niveau 2b (doit aussi être repliable)
    * Sous-élément petit-enfant de niveau 3a
    * Sous-élément petit-enfant de niveau 3b
  * Sous-élément enfant de niveau 2c
* Autre élément parent de niveau 1 sans enfant (doit rester déplié)

### Configuration système et blocs de code

Duis semper. Duis arcu massa, scelerisque vitae, consequat in, pretium a, enim. Pellentesque congue. Ut in risus volutpat libero pharetra tempor. Cras vestibulum bibendum augue. Praesent egestas leo in pede. Praesent blandit odio eu enim.

```bash
# Ce commentaire commençant par un dièse ne doit PAS être traité comme un titre H1
enable_uart=1
# Ce commentaire non plus
dtoverlay=miniuart-bt
```

## Blocs de citation

> Une citation courte sur une seule ligne (doit rester dépliée).

> Première ligne d'un bloc de citation multi-lignes (doit se replier avec la 1re ligne vide suivante).
> Deuxième ligne du bloc de citation.
>
>> Ligne imbriquée dans le même bloc de citation.

Un paragraphe juste après le bloc de citation replié.

> Citation multi-lignes sans ligne vide après.
> Seconde ligne juste avant un titre.
## Tableaux

|Nom|Rôle|
|---|---|
|Vim|Éditeur|
|Markdown|Balisage|

Un paragraphe juste après le tableau replié.

## Notes complémentaires

Ceci est un paragraphe multi-lignes réparti sur
trois lignes consécutives sans ligne vide à l'intérieur.
Il reste déplié par défaut et se replie lorsque `g:prose_markdown_fold_multiline_paragraphs = 1`.

Un dernier paragraphe court avant la fin du fichier.