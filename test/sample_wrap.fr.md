# Suite de tests : formatage et bascule inline

Utilisez ce fichier pour tester `autoload/prose_markdown/wrap.vim` en modes Normal, Insertion et Visuel.

## 1. Mots simples et position du curseur

Placez le curseur sur la lettre `o` du mot `mot` ci-dessous et déclenchez `bold` deux fois :
- 1er déclenchement : `**mot**` (le curseur doit rester sur `o`).
- 2e déclenchement : `mot` (le curseur doit rester sur `o`).

Exemple : Ceci est un simple mot dans une phrase.

## 2. Mots composés et connecteurs internes (`-_.:`)

Déclenchez `bold` sur n'importe quelle partie de chaque jeton ci-dessous. Les connecteurs internes doivent être inclus, tandis que la ponctuation finale doit être exclue :

- Trait d'union : cloche-pied. → attendu : **cloche-pied**.
- Tiret bas (underscore) : nom_de_variable, → attendu : **nom_de_variable**,
- Point (nom de fichier) : config.yaml; → attendu : **config.yaml**;
- Deux-points (espace de noms / heure) : std::vector et 12:30! → attendu : **std::vector** et **12:30**!

## 3. Protection de parité des délimiteurs (`*` vs `**`, `$` vs `$$`)

- Placez le curseur sur `imbriqué` dans **imbriqué** et déclenchez `italic` → `***imbriqué***`. 
- Redéclenchez `italic` → doit revenir à `**imbriqué**` (sans casser le gras). 
- Placez le curseur sur `x` dans $$x$$ et déclenchez `math` .→ `$$$x$$$`, puis à nouveau → `$$x$$`.

Exemple : **imbriqué** et x

## 4. Comportement en mode Insertion

- Passez en mode Insertion tout à la fin de `frappe` (juste après `e`), déclenchez `bold` :
  le curseur doit se placer juste après le `**` fermant pour vous laisser continuer la phrase.
- Passez en mode Insertion au milieu de `milieu` (sur `l`), déclenchez `italic` :
  le curseur doit rester sur `l`.

Exemple : frappe et milieu

## 5. Mode Visuel (mono-ligne et multi-lignes)

- Sélectionnez `plusieurs mots ici` en mode Visuel, déclenchez `guillemets` → `« plusieurs mots ici »`.
- Resélectionnez soit le texte intérieur (`plusieurs mots ici`), soit l'ensemble encadré (`« plusieurs mots ici »`) et redéclenchez `guillemets` → doit se désencadrer proprement.
- Sélectionnez les deux lignes du bloc ci-dessous et déclenchez `comment` deux fois :

Première ligne d'une sélection visuelle multi-lignes
Seconde ligne d'une sélection visuelle multi-lignes

## 6. Préservation du registre par défaut (`"`)

1. Copiez le mot `GARDER` avec `yiw`.
2. Mettez `cible` en gras (`bold`) en mode Normal et `sélection` en mode Visuel.
3. Appuyez sur `p` : cela doit toujours coller `GARDER`.

Exemple : GARDER cible sélection
