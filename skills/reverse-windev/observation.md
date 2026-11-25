# Observation de reverse-windev

Profil lu par `.claude/references/observateur.md`.

## Périmètre

`reverse-windev-<phase>` : la phase du lancement (`sync`, `analyse`, `carto`, `decoupage`, `redaction`), ou `reprise` sans argument (ex. `reverse-windev-analyse`).

## Étapes

Dans l'ordre du lancement, celles que la commande a déroulées :

1. **Synchronisation** (session principale) : rangement des sources, miroir d'`etat.md`, décisions sur les sources.
2. **Chaque analyste** (`reverse-analyste`, description `Analyse <type> <NOM>`), avec les reports de son compte rendu dans `etat.md` et `conventions.md`.
3. **Cartographie** (`reverse-cartographe`, description `Cartographie`).
4. **Validation du découpage** (session principale, avec l'utilisateur).
5. **Chaque rédacteur** (`reverse-redacteur`, description `Rédaction <label>`).
6. **Rapport** (session principale).

## Unité de travail et mesures en plus

L'unité est l'**objet** en phase d'analyse, le **lot** en phase de rédaction. Pour rapporter le coût d'un objet à ce qu'il avait à lire :

```
for o in <catégorie>/<NOM> …; do printf '%s %s lignes, %s pages\n' "$o" "$(grep -c . docs/reverse/$o/sources/code-brut.md 2>/dev/null)" "$(pdfinfo docs/reverse/$o/sources/export-windev.pdf 2>/dev/null | sed -n 's/^Pages: *//p')"; done
```

Pour une table : son nombre de rubriques et de rangées (`.claude/scripts/xlsx.sh <fichier> 1`, en-têtes de section).

Tableau « Coût par unité de travail » :

| Objet | Sources | Éq. | Éq. / 100 lignes | Requêtes | Contexte max | Remarque |
|---|---|---|---|---|---|---|

Pour un lot : son nombre d'objets et de fiches lues, l'éq. du rédacteur et l'éq. par point du lot.

## Lire les chiffres

- Un analyste coûte cher quand il garde un gros contexte sur beaucoup de requêtes : export PDF lu en entier au lieu de section par section (`windev.md`), `code-brut.md` relu, `fiche.md` réécrite d'un bloc à chaque correction au lieu d'un `Edit`.
- Une table peut coûter plus qu'une fenêtre : ses recherches (`grep`) dans toutes les sources qui l'utilisent sont du vrai travail. Elles deviennent une perte quand elles renvoient des fichiers entiers au lieu des lignes utiles.
- Le contexte initial d'un analyste (`reverse.md`, `windev.md`, `conventions.md`, son modèle) se paie à chaque objet, soit 67 fois sur le reverse : chiffre le gain d'une piste qui l'allège sur ce total.
- Les conventions grossissent au fil de l'analyse : surveille la croissance du contexte initial d'un lancement à l'autre (`wc -c docs/reverse/resultat/conventions.md docs/reverse/resultat/conventions/*.md`). Le sommaire reste sous ~2k caractères, chaque thème sous ~12k (`reverse.md`). Un analyste qui lit tous les thèmes au lieu de ceux de son objet est une perte.
- **Densité des fiches.** La fiche est écrite en sortie (×5) puis lue en entier par le rédacteur à chaque requête. Mesure les caractères de fiche par 100 lignes de source (`wc -c <objet>/fiche.md` rapporté à `code-brut.md` et aux pages de l'export) et compare d'un lancement à l'autre : référence avant la règle « Écris dense » de `reverse-analyste.md`, ~20k caractères en moyenne par fiche (1,34M pour 67 fiches, 2026-11-24). Une fiche qui recopie du code, redit un tableau en prose ou répète un en-tête est une perte ; une fiche longue parce que l'objet a beaucoup de règles et de messages ne l'est pas.
- `Read` sur un PDF entier, ou sur plus de 2 pages, est refusé par le hook `.claude/hooks/pdf-sans-pages.sh` : un refus dans les erreurs d'un analyste est normal (une requête perdue), une série de refus signale un agent qui ne comprend pas le message. Des lectures répétées de 1 ou 2 pages sur le même PDF contournent la règle : signale-les avec leur volume.
- Relire un fichier `tool-results` est une perte (`reverse-analyste.md`, « Borne chaque sortie ») : la recherche se refait, plus étroite, sur la source.
- Un objet passé à 🔄 sans agent lancé dans la même réponse retarde l'analyse (`SKILL.md` §2).
- Les utilisateurs d'une table, d'une procédure ou d'une classe viennent de `utilisateurs.sh`, appelé par l'orchestrateur. Un analyste qui vérifie des utilisateurs pour rien, ou en découvre d'autres, signale une liste fausse : regarde d'abord si l'orchestrateur a bien appelé le script (catégorie `lecture` de la session principale), puis si le script a raté un motif d'usage.
- Les statuts d'`etat.md` se changent par `sed` ancré sur une ligne, sans `Read` : un `Read` suivi d'un `Edit` pour un simple changement de statut est une perte.

## Décidé, à ne pas reproposer

- L'analyste reste en Opus, y compris pour les petites tables. Les fiches sont la base de la cartographie, des lots et des specs, et une erreur s'y propage partout (décidé le 2026-11-24).
- Les corrections ciblées par un agent neuf avec un `Contexte de l'orchestrateur` précis, et `SendMessage` à un agent terminé pour une retouche d'une ligne : 68k à 206k par fiche contre ~450k pour une réanalyse (constaté le 2026-11-24).
