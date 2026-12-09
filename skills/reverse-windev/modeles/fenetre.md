# Modèle : fiche de fenêtre

Modèle tiré d'une fenêtre de fiche et de sa fenêtre de liste. Une section qui ne s'applique pas reste, avec « Sans objet » et la raison en une ligne : la cartographie compte sur des titres stables.

Consignes par section :

- **Appel et paramètres** : la signature de `procédure <NOM>(…)` dans les déclarations globales, le sens de chaque paramètre (entrée, sortie par référence) et les modes qu'il commande. Le nom de la procédure peut différer de celui de la fenêtre : dis-le.
- **Écran** : un tableau par zone (formulaire, table, boutons). Chaque champ a sa rubrique liée (export PDF, « liaison fichier ») ou porte **non lié**. Les listes de valeurs d'une combo ou d'un sélecteur sont données en entier, avec ce qui est stocké (indice ou code).
- **Comportements** : ce qui se passe à l'ouverture, pendant la saisie, à la fermeture et sur chaque bouton, du point de vue de l'utilisateur, en étapes numérotées.
- **Règles de gestion** : chaque contrôle `RG-nn` dans son ordre d'exécution, avec son message exact entre guillemets ; chaque transformation à l'enregistrement `T-nn`. Une règle est bloquante si elle finit par `RepriseSaisie` ou un `retour`, non bloquante si l'utilisateur peut continuer : dis lequel.
- **Données** : chaque fichier touché, son alias dans le code, le type d'accès (lecture, ajout, modification, suppression) et l'usage, puis les rubriques utilisées.

```markdown
# <NOM> : <titre de la fenêtre>

Code : [code.md](code.md) · sources : [sources/](sources/)

## 1. Rôle

<ce que l'utilisateur fait avec cette fenêtre, en deux ou trois phrases, puis ses modes s'il y en a>

## 2. Appel et paramètres

    Ouvre(<NOM>, <p1>, <p2>)

| Paramètre | Sens | Rôle |
|---|---|---|

## 3. Écran

### <zone>

| Champ | Libellé à l'écran | Rubrique | Type / taille | Remarques |
|---|---|---|---|---|

**Boutons** :

| Bouton | Action |
|---|---|

## 4. Comportements

### Ouverture
### Pendant la saisie
### <bouton ou action>
### Fermeture

## 5. Règles de gestion

| # | Règle | Bloquante | Message |
|---|---|---|---|
| RG-01 | | oui | « … » |

Transformations à l'enregistrement :

- **T-01** : …

## 6. Données

| Fichier (alias dans le code) | Accès | Usage |
|---|---|---|

Rubriques utilisées : …

## 7. Dépendances

- table [<NOM>](../../schemas/<NOM>/fiche.md) — <usage> (`HLitRecherche`)
- fenêtre [<NOM>](../<NOM>/fiche.md) — <usage> (`Ouvre`)
- procédure <NOM> **absent** — <usage> (appel)

## 8. Anomalies et points d'attention

| # | Constat | Conséquence |
|---|---|---|
| A-01 | | |

## 9. Questions ouvertes

1. …

## 10. Pistes pour la nouvelle version

- <modèle de données, validation côté API, endpoints, écran>
```
