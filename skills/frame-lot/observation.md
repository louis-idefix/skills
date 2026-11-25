# Observation de frame-lot

Profil lu par `.claude/references/observateur.md`.

## Périmètre

`frame-lot-<label>` : le label du lot (ex. `frame-lot-retour-2026-11-19`, `frame-lot-feature-beneficiaires`). Avec `--reverse`, ajoute `-reverse` (`frame-lot-feature-beneficiaires-reverse`).

## Étapes

Tout se déroule dans la session principale, sans sous-agent : les étapes se distinguent par le temps. Dans l'ordre :

1. **Ranger le lot** : type, label, déplacement ou copie (`--reverse`) vers `docs/lots/<label>/specs.md`.
2. **Comprendre chaque point** : lecture des docs et du glossaire, exploration du code par point ; avec `--reverse`, lecture des sections de fiches citées par les `Sources :`.
3. **Revue question par question** : une question à la fois, réponses écrites dans `specs.md`.
4. **Regrouper en specs**.
5. **Rédiger les brouillons** : lecture des skills `to-spec` et `to-tickets`, specs, tickets, parcours de recette, remontées boilerplate.
6. **Récapitulatif global**, itéré jusqu'à l'accord de l'utilisateur.
7. **Publier** sur GitHub.
8. **Écrire les fichiers du lot** : `etat.md`, `recette.md`, `boilerplate.md`.

Lancé à la main, situe les étapes 3, 6 et 7 par leurs traces : les questions posées (`AskUserQuestion`, catégorie `utilisateur`) et les premiers `gh issue create` (catégorie `gh`) dans les appels.

## Unité de travail et mesures en plus

L'unité est le **point du lot** ; le résultat se compte en specs et tickets publiés.

```
grep -cE '^[0-9]+\. ' docs/lots/<label>/specs.md          # points du lot
grep -c '^> \*\*Q :' docs/lots/<label>/specs.md           # questions de la revue
gh issue list --label <label> --state all --limit 200 --json number,title,createdAt,labels
```

Tableau « Coût par unité de travail » : une ligne par étape, avec son éq., sa part, le nombre de points, de questions ou de tickets qu'elle a traités, et l'éq. par point.

## Lire les chiffres

- Le contexte ne fait que grossir d'une étape à l'autre, dans une seule session : chaque requête de la revue (étape 3) et du récapitulatif (étape 6) repaie toute l'exploration de l'étape 2. Une exploration trop large (fichiers entiers, code sans rapport avec un point) se paie donc plusieurs fois.
- La revue attend l'utilisateur : sa durée n'est pas une perte. Son coût en tokens se compte en requêtes × contexte : une question reposée, ou une réponse que la mémoire, une ADR ou le glossaire donnaient déjà, est une perte.
- La lecture des skills `to-spec` et `to-tickets` (étape 5) est un socle fixe à chaque lancement.
- Les publications (`gh`) sont nombreuses mais légères : une sortie `gh` non filtrée (`--json` sans liste de champs) est une perte.
- Avec `--reverse`, une fiche lue en entier au lieu des sections citées est une perte, multipliée par le nombre de points qui la citent.
- Avec `--reverse`, le skill est autonome : il ne pose aucune question et n'attend pas d'accord sur le récapitulatif. Un `AskUserQuestion` en dehors des arrêts d'entrée est une perte.

## Décidé, à ne pas reproposer

Aucune décision pour l'instant.
