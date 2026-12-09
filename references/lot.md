---
metadata:
  version: 1.1.0
---

# Fichiers d'un lot

Référence commune à `frame-lot` (qui crée le lot) et `implement-lot` (qui l'implémente). Un **lot** est un fichier de points numérotés écrit par l'utilisateur, rangés par section (`## Folder`, `## Calcul`…) ; chaque point se désigne par `<Section> <n>`. Deux types :

- `retour` : retours de test sur ce qui existe ;
- `feature` : une ou plusieurs features décrites par l'utilisateur.

Le **label** du lot nomme aussi son dossier `docs/lots/<label>/` :

- `retour-<AAAA-MM-JJ>`, date de la session de test (ex. `retour-2026-11-19`) ;
- `feature-<nom-court>`, en kebab-case, donné par l'utilisateur ou proposé depuis le titre du lot (ex. `feature-generation-pdf`).

**GitHub fait foi** : un ticket fermé est fait. `etat.md` en est le miroir lisible, tenu à jour par les skills.

## Cases

Chaque ligne à suivre commence par une case emoji :

| Case | `etat.md` | `recette.md` | `boilerplate.md` |
|---|---|---|---|
| ⬜ | à faire | à passer | à reporter |
| ✅ | ticket fermé | parcours conforme | reportée dans le boilerplate |
| ❓ | bloqué, `needs-info` | | |
| ❌ | | parcours en échec, bug noté en remarque | |

## Les fichiers

| Fichier | Contenu | Écrit par |
|---|---|---|
| `docs/lots/<label>/specs.md` | Le lot de l'utilisateur, avec les questions et réponses sous chaque point | l'utilisateur, puis `frame-lot` (Q/R) |
| `docs/lots/<label>/etat.md` | Specs, tickets cochés, écartés, remarques | `frame-lot` (création), puis l'orchestrateur d'`implement-lot` |
| `docs/lots/<label>/recette.md` | Parcours utilisateur à cocher, 1 ou 2 par ticket | `frame-lot`, ajusté par l'orchestrateur d'`implement-lot` ; coché par l'utilisateur |
| `docs/lots/boilerplate.md` | Remontées vers le boilerplate, tous lots confondus | `frame-lot` (ajout en fin), puis l'orchestrateur d'`implement-lot` (remarques) |

Un sous-agent qui implémente une spec ne touche aucun de ces fichiers : il rend ses remarques dans son compte rendu, et l'orchestrateur les écrit. Ainsi les worktrees parallèles n'entrent jamais en conflit sur eux.

## `etat.md`

Créé avec toutes les cases à ⬜. Les remarques et la question d'un ticket ❓ se rangent sous la ligne du ticket, en sous-liste.

```markdown
# État du lot <label>

Label : `<label>` · Généré le <AAAA-MM-JJ>
Lots amont : <labels, depuis decoupage.md ; lot issu du reverse seulement>

## Corrections et features

### #<n> <titre de la spec>
Points : <Section> <n>, …
- ✅ #<n> <titre du ticket>
  - Remarque : <amélioration, cohérence, impact sur un autre ticket>
- ❓ #<n> <titre du ticket>
  - Question : <question qui bloque le ticket>
- ⬜ #<n> <titre du ticket> — bloqué par #<n>
- ⬜ #<n> <titre du ticket> — bloqué par #<n>, #<n> (<lot amont>)

## Diagnostics et bugs

### #<n> <titre de la spec>
Points : <Section> <n>
- ⬜ #<n> Diagnostic : <symptôme>
- ⬜ #<n> <titre du ticket> — bloqué par #<n>

## Écartés

- <Section> <n> : <raison>

## Tests rouges hors spec

- ⬜ `<test>` — vu par la spec #<n> : <ce qu'il semble toucher>
- ✅ `<test>` — repassé vert avec la spec #<n>
```

« Tests rouges hors spec » liste les tests de la suite complète qu'un agent a trouvés rouges sans que sa spec l'explique. Chaque agent la lit avant de commencer : si sa spec touche le code d'un de ces tests, il le prend en compte.

## `recette.md`

Un parcours décrit ce que fait l'utilisateur à l'écran, pas le code. Pas de parcours pour un ticket `Diagnostic : …` : celui du ticket de correction rejoue le symptôme. Un ticket sans effet visible reçoit un parcours de non-régression.

**Pas d'écran qui n'existe pas encore.** Un parcours à l'écran ne se rédige que si l'écran existe déjà ou est livré par ce ticket ou par un ticket qui le bloque. Si l'écran arrive avec un ticket ultérieur, le parcours à l'écran va sous ce ticket-là, et le ticket courant se recette **sans interface**, par un mode opératoire que l'utilisateur rejoue tel quel :

- **SQL** : la requête complète, lancée par `docker exec -it ac_<PROJECT_NAME>_database psql -U postgres -d ac-<PROJECT_NAME> -c "<requête>"` (noms tirés du `.env` de la racine) ;
- **API** : méthode, URL complète sur `localhost:<BACKEND_PORT>`, en-tête d'authentification et comment obtenir le jeton, paramètres de route, query et corps, par exemple sous forme de commande `curl` ;
- **commande** : script ou commande npm à lancer, avec ses arguments.

L'`Attendu` donne alors le résultat exact à constater : lignes et colonnes rendues, code HTTP et champs du JSON, sortie de la commande.

```markdown
# Recette du lot <label>

Label : `<label>` · Généré le <AAAA-MM-JJ>

## #<n> <titre de la spec>

### #<n> <titre du ticket>

**<nom court du parcours>**
Prérequis : <rôle connecté>, <données de départ, ex. dossier du seed>
- ⬜ <action>
- ⬜ Attendu : <ce que l'utilisateur doit constater>

**<nom court du parcours>** (sans interface : <écran> livré avec #<n>)
Prérequis : <données de départ>
- ⬜ <SQL | API | commande> :
  ```
  <requête, appel curl ou commande, prête à copier>
  ```
- ⬜ Attendu : <lignes, code HTTP et champs, ou sortie attendus>
```

## `boilerplate.md`

Une remontée concerne un ticket qui touche le core (`domains/core`, `features/core`, `components/core`, backend et frontend) ou qui livre une feature générique, sans métier du projet (ex. génération de PDF). Le ticket l'implémente tout de suite dans le projet ; la remontée la reporte dans `api_comtat_boilerplate` à la prochaine mise à jour. On ajoute en fin de fichier, on ne modifie pas une entrée existante sauf pour y ajouter une remarque d'implémentation.

```markdown
# Remontées vers le boilerplate

À reporter dans `api_comtat_boilerplate` à la prochaine mise à jour. Passer une remontée à ✅ une fois reportée.

## ⬜ <notion> — `<label>`, #<n>
Type : core | feature générique | correspondance
Fichiers : <chemins dans ce projet>
<spec courte : ce que le boilerplate doit offrir, sans le métier du projet>
- Remarque d'implémentation : <écart entre la remontée et ce qui a été livré>
```

Une remontée de type `correspondance` vient de `/cadrer-reverse` : elle reporte une entrée nouvelle du catalogue `.claude/references/correspondances-windev.md`. Son titre est `## ⬜ <motif> — cadrage <application>`, sa ligne `Fichiers` pointe le catalogue, et son corps recopie l'entrée.
