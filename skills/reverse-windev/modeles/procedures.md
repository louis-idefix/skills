# Modèle : fiche d'une collection de procédures

Un fichier de procédures globales regroupe des procédures sans lien entre elles. La fiche les documente **une par une**, chacune avec sa signature, son contrat et ses appelants. L'orchestrateur te donne les objets qui citent la collection ; l'appelant de chaque procédure s'y trouve par `grep -n '<PROCEDURE> *('`.

Une procédure qui fait de l'accès aux données pour tout le monde (une surcouche des fonctions H*, appelée par la plupart des fenêtres) mérite une description exhaustive : toutes les fiches vont s'y référer. Donne alors chaque valeur de paramètre possible et son effet.

```markdown
# <NOM> : <thème de la collection>

Code : [code.md](code.md) · sources : [sources/](sources/)

## 1. Rôle

<ce que regroupe la collection, en deux phrases>

| Procédure | Rôle | Appelée par |
|---|---|---|
| [ACCES_HF](#acces_hf) | Surcouche de lecture HFSQL | 34 objets |

## 2. Procédures

### ACCES_HF

    ACCES_HF(nomfic, ncle, valcle, ordre)

| Paramètre | Sens | Valeurs |
|---|---|---|

Renvoie : …

Comportement :

1. …

Règles et effets de bord : <variables globales lues ou écrites, fichiers touchés, messages>

Appelée par : fenêtre [CLIENT_FICHE](../../fenetres/CLIENT_FICHE/fiche.md), …

## 3. Dépendances

- table [<NOM>](../../schemas/<NOM>/fiche.md) — <usage> (<procédure>)

## 4. Anomalies et points d'attention

| # | Procédure | Constat | Conséquence |
|---|---|---|---|

## 5. Questions ouvertes

1. …

## 6. Pistes pour la nouvelle version

- <ce que devient chaque procédure : service, utilitaire, supprimée car propre au client lourd>
```
