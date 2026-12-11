---
name: dispatch-lot
argument-hint: "<#n | clone-<PROJET>-<n>> [PROJET…] [--all] [--fix \"<correctif>\"] [--observe]"
description: Clone une spec GitHub et ses tickets du projet courant vers d'autres projets, sous un label commun clone-<PROJET>-<n>, ou y reporte un correctif avec --fix.
model: opus
effort: low
disable-model-invocation: true
metadata:
  version: 0.2.0
---

# Cloner une spec dans d'autres projets

Tu clones une **spec** (une issue GitHub) et ses **tickets** (ses sous-issues) du projet courant vers d'autres projets. Tu n'écris aucun fichier dans les projets cibles : le lot de chaque clone se crée au premier `/implement-lot #<n>` lancé dans ce projet (lot express, `.claude/references/lot.md`).

## Projets

Les arguments nomment les projets par leur code. Les dépôts appartiennent au même compte GitHub que le projet courant (`gh repo view --json owner,name`).

| Code | Dépôt |
|---|---|
| `DETVTS` | `api_comtat_DETVTS` |
| `IDRABO` | `api_comtat_IDRABO` |
| `DAS` | `api_comtat_DAS` |
| `boilerplate` | `api_comtat_boilerplate` |


Le projet **source** est le projet courant. S'il ne figure pas dans la table, arrête-toi et signale-le.

## Arguments

| Argument | Effet |
|---|---|
| `#n` | La spec à cloner. Un ticket désigne sa spec parente. |
| `clone-<PROJET>-<n>` | Une spec déjà clonée, par son label. Sert surtout avec `--fix`. |
| `PROJET…` | Les projets cibles, par leur code. |
| `--all` | Tous les projets de la table, sauf la source. Avec `--fix` : tous les projets qui ont le label. |
| `--fix "<correctif>"` | Reporte un correctif dans les clones existants (section 3). |
| `--observe` | Ajoute le bilan de consommation en fin de cycle (section 4). |

Sans projet cible ni `--all`, demande les cibles.

## Label de clone

Le label `clone-<PROJET source>-<n° de la spec source>` (ex. `clone-DETVTS-141`) se pose sur la spec et sur chacun de ses tickets, dans la source comme dans chaque cible. Il relie les clones entre eux : les numéros des issues changent d'un projet à l'autre, le label non. Crée-le dans chaque dépôt s'il manque (`gh label create`).

## 1. Préparer

1. Lis la spec source et ses sous-tickets : titre, corps, labels, état, dépendances natives (`docs/agents/issue-tracker.md`).
2. Vérifie l'accès à chaque dépôt cible (`gh repo view <owner>/<dépôt>`). Un dépôt inaccessible sort des cibles et va dans le rapport.
3. Cherche le label de clone dans chaque cible (`gh issue list -R <owner>/<dépôt> --label <label> --state all --json number`). Une cible qui l'a déjà est sautée, et signalée dans le rapport. Pour y reporter un changement, il faut `--fix`.
4. Présente le récapitulatif en une fois : spec et tickets à cloner, projets cibles, projets sautés et pourquoi. Demande une seule confirmation avant de publier.

Terminé quand l'utilisateur a validé la liste des cibles.

## 2. Cloner

Pour chaque projet cible :

1. Publie la spec, puis ses tickets dans l'ordre des dépendances, bloqueurs d'abord. Chaque issue reçoit le label de clone, `ready-for-agent`, et la ligne `Cloné depuis <owner>/<dépôt source>#<n>` en tête du corps.
2. Remplace dans les corps les numéros source par les numéros du clone : `## Spec #<n>` et la section « Bloqué par ».
3. Rattache chaque ticket à la spec en sous-issue, et pose les dépendances natives entre clones.

Pose enfin le label de clone sur la spec et les tickets source.

<!-- À préciser :
- labels copiés en plus du label de clone et de ready-for-agent (bug, enhancement…) ;
- tickets source déjà fermés : clonés ou non ;
- commentaires (réponses aux needs-info) : copiés ou non ;
- blocage vers un ticket d'un autre lot de la source : arête retirée et signalée ?
- lignes « Sources reverse » et images jointes, propres au dépôt source.
-->

Terminé quand chaque cible a sa spec et ses tickets, avec leurs sous-issues et leurs dépendances.

## 3. Reporter un correctif (`--fix`)

Le correctif a été trouvé et corrigé dans un projet ; il reste à le reporter dans les autres. Retrouve la spec clonée de chaque cible par son label : c'est l'issue qui porte le label sans section `## Spec`.

Dans chaque cible, sauf le projet courant :

1. Crée un ticket `Correctif : <résumé>`. Son corps commence par `## Spec` suivi de `#<spec du clone>` et décrit le correctif à partir du texte de l'utilisateur. Il porte le label de clone et `ready-for-agent`.
2. Rattache-le à la spec du clone en sous-issue.
3. Si la spec du clone est fermée, rouvre-la : `/implement-lot #<spec>` prendra alors le nouveau ticket.

Demande une confirmation avant de publier, comme au point 4 de la section 1.

Terminé quand chaque cible a son ticket de correctif sous sa spec.

## 4. Rapport

Avec `--observe`, lis `.claude/references/observateur.md` et suis-le pour `/dispatch-lot`, dans ta session et non en sous-agent : tu sais déjà ce qui s'est passé à chaque étape. Sans `--observe`, passe directement au rapport.

Termine par ce rapport. Une ligne par issue source, une colonne par projet cible. Omets toute section vide.

```markdown
## Clone `<label>` — <n> issues dans <n> projets

Consommation (avec `--observe`) : <total éq.>, surtout <étape la plus coûteuse> · piste : <meilleure piste> ([bilan](<lien>))

| Source <PROJET> | <PROJET> | <PROJET> |
|---|---|---|
| Spec #<n> <titre> | #<n> | #<n> |
| #<n> <titre du ticket> — bloqué par #<n> | #<n> | #<n> |

### ⏭️ Sautés
- <PROJET> : <déjà cloné (#<spec>) | dépôt inaccessible>

### ▶️ Suite
- <PROJET> : `/implement-lot #<spec du clone>`
```

Avec `--fix`, le tableau a une seule ligne par projet : spec du clone, ticket de correctif créé, spec rouverte ou non.
