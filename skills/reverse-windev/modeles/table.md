# Modèle : fiche de table

Une table HFSQL : `sources/table.xlsx` pour la structure, `sources/donnees.xlsx` pour les données réelles. Pas de `code.md`.

La fiche d'une table est la **source du vocabulaire** : le sens de chaque rubrique se lit dans son nom, dans les données, et dans le code qui la lit ou l'écrit. L'orchestrateur te donne les utilisateurs de la table : cherche-y chaque rubrique par `grep -n`, sans relancer de recherche sur tout le reverse. Un sens trouvé ainsi est **[déduit]** et cite l'objet où il a été vu.

Les données servent à décrire chaque rubrique : remplissage, valeurs distinctes d'un code, format réel (espaces de complément, dates vides, SIRET en notation scientifique). Ne recopie aucune valeur nominative (`reverse.md`, « Données réelles »).

```markdown
# <NOM> : <ce que représente un enregistrement>

Sources : [sources/](sources/)

## 1. Rôle

<ce que représente un enregistrement, qui le crée, qui le lit, en deux ou trois phrases ; volumétrie : <n> enregistrements dans l'export>

## 2. Rubriques

| Rubrique | Type / taille | Clé | Sens | Données réelles |
|---|---|---|---|---|
| CLCLEUNIK | Identifiant automatique 4 | unique | Clé primaire | 1 à 560, sans trou |
| TYPCLI | Entier non signé 1 | | Type de client : 1 particulier, 2 société [déduit, CLIENT_FICHE] | 1 : 12 %, 2 : 88 % |

## 3. Clés et index

| Clé | Rubriques | Type | Usage connu |
|---|---|---|---|

## 4. Valeurs codées

<pour chaque rubrique codée : la liste complète des valeurs, leur sens et d'où il vient>

## 5. Relations

| Rubrique | Vers | Cardinalité | Preuve |
|---|---|---|---|
| CODFAM | [FAMILLE](../FAMILLE/fiche.md).CODFAM | n → 1 | même rubrique ; `HLitRecherche(FAMILLE, CODFAM, CL.CODFAM)` dans CLIENT_FICHE [déduit] |

## 6. Qualité des données

<incohérences relevées dans l'export : valeurs hors liste, obligatoires vides, doublons, formats mélangés. À traiter à la reprise des données>

## 7. Dépendances

- fenêtre [<NOM>](../../fenetres/<NOM>/fiche.md) — lecture, ajout, modification

## 8. Anomalies et points d'attention

| # | Constat | Conséquence |
|---|---|---|

## 9. Questions ouvertes

1. …

## 10. Pistes pour la nouvelle version

- <entité, types cible, contraintes, normalisation, reprise des données>
```

Dans « Dépendances », liste les utilisateurs de la table donnés par l'orchestrateur : la table est analysée tôt, avant les fiches qui la citent, donc ses dépendances pointent vers des fiches qui n'existent peut-être pas encore. Le lien reste valable : le chemin est connu.
