# Observation d'implement-lot

Profil lu par `.claude/references/observateur.md`.

## Périmètre

`implement-lot-<label>-<specs>` : le label du lot et les specs du lancement (ex. `implement-lot-retour-2026-11-19-spec-76`).

## Étapes

Dans l'ordre du lancement :

1. **Préparation** (session principale) : lecture d'`etat.md`, liste des tickets, branche et worktree d'intégration.
2. **Chaque agent de spec** (`spec-implementer`, un par spec).
3. **Fusions et docs** (session principale) : fusion en avance rapide, report dans `etat.md`, `recette.md`, `boilerplate.md`, fermeture des tickets.
4. **Revue** : les deux axes du `code-review` ensemble.
5. **Agent de correction de la revue** (`spec-implementer` sur `revue-<label>`).
6. **Nettoyage et fusion finale** (session principale).

## Unité de travail et mesures en plus

L'unité est le **ticket**, regroupé par spec. Pour situer chaque ticket dans le temps :

```
git log --format='%h %cI %s' <départ du lot>..lot/<label>
```

Les heures d'`observateur.sh` sont en UTC, celles des commits en heure locale.

Tableau « Coût par unité de travail » : une ligne par spec (agent), avec ses tickets, leur durée entre commits, l'éq. de l'agent et l'éq. par ticket.

## Lire les chiffres

- Un agent de spec coûte surtout par son contexte qui grossit d'un ticket à l'autre : un ticket lourd (migration, import, changement de schéma) traité avant des légers fait payer son contexte à tous ceux qui suivent.
- Les tests passent par `.claude/scripts/tests.sh` : un environnement de test monté à la main, ou une sortie de test non filtrée, est une perte.
- Un rebase demandé à un agent (`SendMessage`) après la fusion d'une autre spec est normal ; plusieurs rebases pour la même spec signalent un ordre de frontière à revoir.

## Décidé, à ne pas reproposer

- Un agent par spec, même si un ticket travaille sur une autre couche. Un agent de plus coûte autant que le contexte qu'il ferait gagner (décidé le 2026-11-23).
