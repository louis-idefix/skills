# Observation d'update-folder

Profil lu par `.claude/references/observateur.md`.

## Périmètre

`update-folder-<changement>` : le changement de l'entité en kebab-case, tiré de l'écart validé à l'étape 2 (ex. `update-folder-taux-augmentation`, `update-folder-3-colonnes`).

## Étapes

Tout se déroule dans la session principale, sans sous-agent. Dans l'ordre :

1. **Comparer** : lecture de l'entité et des projections, écart par colonne.
2. **Auditer et interroger** : pièges de l'entité, questions, attente de l'accord de l'utilisateur.
3. **Écrire l'entité** : annotations et corrections validées.
4. **Backend** : DTO request et response, service.
5. **Frontend** : schémas, server actions, champs, modales.
6. **Vérifier** : `tsc` et lint des deux côtés, démarrage du backend, schéma de la base.

## Unité de travail et mesures en plus

L'unité est la **colonne de l'écart** (ajoutée, supprimée ou modifiée).

```
git diff --stat -- src/backend/src/domains/core/folder src/frontend/domains/core src/frontend/features/core/folders src/frontend/components/core/fields
git diff -U0 -- src/backend/src/domains/core/folder/folder.entity.ts | grep -cE '^[+-] *@(Column|ManyTo|OneTo)'
```

Tableau « Coût par unité de travail » : une ligne par étape, avec son éq., sa part et les fichiers qu'elle a modifiés, puis le total rapporté au nombre de colonnes de l'écart.

## Lire les chiffres

- Les étapes 4 et 5 touchent une dizaine de fichiers connus d'avance (chemins listés en tête du skill) : une recherche large (`find`, `grep -r` sur tout `src/`) pour les retrouver est une perte, sauf le `grep` des montages de modales, voulu.
- `fields.tsx` et les modales grossissent avec l'entité : les lire en entier à chaque passage, au lieu de la zone à modifier, se paie à chaque requête suivante.
- L'étape 6 coûte surtout du temps (`tsc`, lint, démarrage du conteneur) : une attente par boucle sur `docker logs`, ou une sortie de `tsc` non filtrée, coûte aussi des tokens.
- Une erreur `tsc` corrigée puis réapparue signale une projection écrite sans suivre la table de correspondance du skill.
- L'étape 2 attend l'utilisateur : sa durée n'est pas une perte ; une question déjà réglée par une annotation de l'entité en est une.

## Décidé, à ne pas reproposer

Aucune décision pour l'instant.
