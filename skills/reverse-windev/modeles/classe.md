# Modèle : fiche de classe

Les classes portent souvent le cœur technique (génération d'un fichier d'échange, envoi par messagerie…). Documente les **formats produits** avec précision : un enregistrement à positions fixes se décrit position par position, avec la source de chaque zone.

L'orchestrateur te donne les objets qui citent la classe ; ce que chacun en fait s'y trouve par `grep -n 'est un <Classe>'`, puis par l'appel de ses méthodes.

```markdown
# <NOM> : <ce que fait la classe>

Code : [code.md](code.md) · sources : [sources/](sources/)

## 1. Rôle

<ce que la classe fait, pour qui, dans quel flux : deux ou trois phrases>

## 2. Membres

| Membre | Type | Sens |
|---|---|---|
| m_nTypeDeclaration | entier | 1 = initiale, 2 = rectificative |

## 3. Cycle de vie

<instanciation, constructeur, ordre d'appel des méthodes dans le flux nominal>

## 4. Méthodes

### <Méthode>(<paramètres>)

| Paramètre | Sens |
|---|---|

Renvoie : …

Comportement :

1. …

## 5. Formats produits

### <fichier ou message produit>

| Position | Longueur | Zone | Source | Règle |
|---|---|---|---|---|

## 6. Règles de gestion

| # | Règle | Méthode |
|---|---|---|
| RG-01 | | |

## 7. Dépendances

- table [<NOM>](../../schemas/<NOM>/fiche.md) — <usage> (<méthode>)
- fenêtre [<NOM>](../../fenetres/<NOM>/fiche.md) — instancie la classe

## 8. Anomalies et points d'attention

| # | Constat | Conséquence |
|---|---|---|

## 9. Questions ouvertes

1. …

## 10. Pistes pour la nouvelle version

- <service cible, découpage, ce qui reste propre au client lourd>
```

« Formats produits » n'a d'objet que pour une classe qui écrit un fichier ou un message : sinon, « Sans objet ».
