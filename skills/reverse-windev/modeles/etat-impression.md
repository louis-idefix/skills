# Modèle : fiche d'état d'impression

Un **état** WinDev est un document imprimé (liste, formulaire, récapitulatif). À ne pas confondre avec `etat.md`, le suivi du reverse.

La fiche décrit ce que **voit le lecteur du document** : sa source de données, ses sélections, ses ruptures et ses totaux. Les fenêtres qui l'impriment se trouvent par `grep -rln 'iImprimeEtat( *<NOM>' docs/reverse/*/*/sources/code-brut.md`.

```markdown
# <NOM> : <titre du document>

Code : [code.md](code.md) · sources : [sources/](sources/)

## 1. Rôle

<ce que le document montre, à qui, quand on l'imprime : deux ou trois phrases>

## 2. Appel et paramètres

    iImprimeEtat(<NOM>, <p1>)

| Paramètre ou variable lue | Origine | Rôle |
|---|---|---|
| FACTURE_LISTE.COMBO_ETAT | fenêtre appelante | filtre sur l'état de la facture |

## 3. Source de données et sélection

<fichier, requête ou lecture programmée ; filtres ; tri>

## 4. Mise en page

| Bloc | Contenu | Règle |
|---|---|---|
| Haut de page | Libellé de sélection | construit à partir des choix de l'appelant |
| Corps | une ligne par … | |
| Bas de rupture | sous-total par … | |

## 5. Valeurs calculées

| # | Valeur | Calcul |
|---|---|---|
| C-01 | | |

## 6. Dépendances

- fenêtre [<NOM>](../../fenetres/<NOM>/fiche.md) — imprime l'état (`iImprimeEtat`)
- table [<NOM>](../../schemas/<NOM>/fiche.md) — source

## 7. Anomalies et points d'attention

| # | Constat | Conséquence |
|---|---|---|

## 8. Questions ouvertes

1. …

## 9. Pistes pour la nouvelle version

- <génération PDF côté serveur, export, écran de consultation à la place>
```

Sans export PDF, la mise en page n'est connue que par le code : marque **[déduit]** ce qui en découle.
