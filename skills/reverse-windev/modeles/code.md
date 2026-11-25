# Modèle : code.md

Commun aux fenêtres, aux états, aux procédures et aux classes (une table n'a pas de `code.md`). Le code est **recopié tel quel**, jamais réécrit ni corrigé : c'est la preuve sur laquelle s'appuie la fiche. Seuls les blancs en excès (lignes vides en série) sont retirés.

Rangement selon la catégorie :

- fenêtre : la fenêtre (déclarations globales, fin d'initialisation, fermeture), puis les champs dans l'ordre de l'écran, puis les boutons ;
- état : l'état (déclarations, ouverture), puis les blocs dans l'ordre d'impression ;
- procédures : une section par procédure, dans l'ordre du fichier ;
- classe : la déclaration, le constructeur et le destructeur, puis une section par méthode.

Chaque titre d'événement rattaché par recoupement porte *(déduit)* (`windev.md`, « code-brut.md »). Un bloc identique sur plusieurs événements est donné une fois, sous un titre qui liste ses événements.

```markdown
# <NOM> : code par événement

Code reconstitué à partir de :

- [sources/export-windev.pdf](sources/export-windev.pdf) : <ce que l'export apporte, ce qu'il a perdu>
- [sources/code-brut.md](sources/code-brut.md) : <complet ou non>

---

## Fenêtre <NOM>

### Déclarations globales (initialisation)

    ```windev
    <code>
    ```

## Champs

### <CHAMP> : <événement> *(déduit)*

## Boutons

### <BOUTON> : clic
```

Le bloc de code de chaque événement est encadré par un bloc ` ```windev `.
