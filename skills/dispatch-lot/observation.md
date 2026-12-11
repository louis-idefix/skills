# Observation de dispatch-lot

Profil lu par `.claude/references/observateur.md`.

## Périmètre

`dispatch-lot-<label>` : le label de clone (ex. `dispatch-lot-clone-DETVTS-141`). Avec `--fix`, ajoute `-fix`.

## Étapes

Tout se déroule dans la session principale, sans sous-agent. Dans l'ordre :

1. **Préparer** : lecture de la spec source et de ses tickets, accès aux dépôts, recherche des clones existants, confirmation.
2. **Cloner** (ou **Reporter un correctif** avec `--fix`) : publications `gh`.
3. **Rapport**.

## Unité de travail et mesures en plus

L'unité est l'**issue publiée** (spec, ticket ou correctif, dans un projet cible).

```
gh issue list -R <owner>/<dépôt> --label <label> --state all --json number,createdAt   # par cible
```

Tableau « Coût par unité de travail » : une ligne par projet cible, avec son éq. et le nombre d'issues publiées.

## Lire les chiffres

- Le skill ne lit pas de code : tout ce qui n'est pas un appel `gh` ou la confirmation est suspect.
- Une sortie `gh` non filtrée (`--json` sans liste de champs, `gh issue view` sans `--json`) est une perte, multipliée par le nombre de cibles.

## Décidé, à ne pas reproposer

Aucune décision pour l'instant.
