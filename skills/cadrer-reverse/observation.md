# Observation de cadrer-reverse

Profil lu par `.claude/references/observateur.md`.

## Périmètre

`cadrer-reverse-<application>`, `<application>` étant le nom de l'en-tête d'`etat.md`. Un lancement limité à des lots passés en argument ajoute `-partiel` (`cadrer-reverse-<application>-partiel`).

## Étapes

Dans l'ordre :

1. **Fixer le périmètre** : session principale, lecture d'`etat.md` et de `cadrage.md`.
2. **Connaître le socle** : session principale (README, découpage, modèle de données) et sous-agent `Inventaire du boilerplate`.
3. **Repérer les questions transverses** : un sous-agent `Repérage <label>` par lot, puis, dans la session principale, la fusion des comptes rendus et la lecture des points cités.
4. **Revue question par question** : session principale, réponses écrites dans `cadrage.md`.
5. **Écrire les décisions** : session principale, ADR, glossaire, catalogue, remontées, suivi.

Lancé à la main, situe l'étape 4 par les questions posées (`AskUserQuestion`, catégorie `utilisateur`) et les écritures dans `cadrage.md`, et l'étape 5 par la lecture du skill `domain-modeling`.

## Unité de travail et mesures en plus

Deux unités : le **lot** pour le repérage (étape 3), la **notion retenue** pour la revue et l'écriture (étapes 4 et 5).

```
wc -c docs/reverse/resultat/lots/*.md                       # taille de chaque lot repéré
grep -c '^## ' docs/reverse/resultat/cadrage.md             # notions retenues (sections)
grep -c '^> \*\*Q :' docs/reverse/resultat/cadrage.md       # questions posées
grep -c '^Portée : catalogue' docs/reverse/resultat/cadrage.md   # notions acquises ou versées au catalogue
ls docs/adr/ | wc -l                                         # ADR
grep -c '^## ' .claude/references/correspondances-windev.md # entrées du catalogue
```

Tableau « Coût par unité de travail » : une ligne par sous-agent `Repérage <label>`, avec la taille du lot en Ko, son éq. et son éq. par Ko ; puis une ligne pour la revue, avec le nombre de questions et l'éq. par question.

## Lire les chiffres

- Le repérage est le gros poste attendu : chaque sous-agent lit un lot entier, une seule fois. Un sous-agent qui lit d'autres fichiers que son lot et le catalogue, ou un éq. par Ko deux fois au-dessus de la médiane, est une perte.
- La session principale ne doit jamais lire un lot en entier : seulement les points cités, par `grep -n` puis `sed -n`. Un lot de `lots/` dans « Fichiers lus plusieurs fois » ou dans les sorties volumineuses de la session principale est la perte la plus chère, car la revue repaie ce contexte à chaque question.
- La revue attend l'utilisateur : sa durée n'est pas une perte. Une question posée sur une notion déjà acquise (catalogue, `cadrage.md`, ADR) en est une.
- D'une application à l'autre, la part de notions acquises doit croître et le nombre de questions baisser : c'est la mesure de l'utilité du catalogue. Compare-les au bilan précédent quand il porte sur une autre application.

## Décidé, à ne pas reproposer

- Un sous-agent de repérage par lot, la session principale ne lit pas les lots — les lots d'une application pèsent couramment plusieurs centaines de Ko (520 Ko pour 13 lots à la première reprise), trop pour une session qui doit ensuite questionner (décidé le 2026-11-25).
