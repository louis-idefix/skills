# Référence WinDev pour le reverse

Ce qui vaut pour tout projet WinDev, et qu'un analyste doit savoir pour lire les sources sans se tromper. Ce qui est propre au projet repris est dans `docs/reverse/resultat/conventions.md`.

## Lire les sources

### `export-windev.pdf` : « Impression de la documentation technique »

Il donne la **structure** : informations générales, liste des champs avec leur type, leur taille, leur masque, leur état initial et leur **liaison fichier** (rubrique liée), puis la liste des événements qui contiennent du code. Il **perd du code** de façon irrégulière : la plupart des événements de champs, ou la fin des « Déclarations globales » après la ligne `global`. Pour le code, c'est `code-brut.md` qui fait foi.

Un export dépasse souvent 50 pages, parfois plus de 100 pour une grosse fenêtre. Son texte est déjà extrait à côté de lui, dans `sources/export-windev.txt` (par l'orchestrateur). Ne le lis pas d'une traite :

1. la table des sections : `grep -n '^Partie [0-9] ›' sources/export-windev.txt | uniq` (en-têtes du type `Partie 1 › Fenêtre WINDEV › CLIENT_FICHE › Champs`) ;
2. lis section par section avec `sed -n '<début>,<fin>p'`, en commençant par « Informations générales » et les champs ;
3. les liaisons fichier se trouvent toutes d'un coup : `grep -nE '\b[A-Z_]+\.[A-Z_0-9]+\b' sources/export-windev.txt`.

Si `export-windev.txt` manque, extrais-le dans ton scratchpad (`pdftotext -layout`) et signale-le dans ton compte rendu (rubrique `Sources`).

Si la mise en page textuelle est illisible (tableau éclaté), lis les pages concernées par l'outil `Read` (`pages`).

### `code-brut.md` : « Tous les codes »

Le code est complet, mais **sans les titres d'événements**. Rattache chaque bloc à son événement en recoupant :

- la liste des événements de l'export PDF, dans son ordre ;
- le contenu : un bloc qui commence par `procédure <NOM_FENETRE>(…)` est la déclaration globale ; un bloc qui teste `MoiMême` ou nomme un seul champ appartient à ce champ ; un bloc qui finit par `Ferme()` est le plus souvent un bouton ;
- l'ordre des blocs, qui suit celui de l'éditeur : fenêtre (déclarations globales, fin d'initialisation, fermeture), puis champs.

Un rattachement par recoupement est **[déduit]**. Des blocs identiques répétés (par exemple un marqueur de modification `Gmodf1=Vrai` sur chaque champ) se documentent une seule fois, avec la liste des champs qui le portent.

Un nom de fichier peut mentir : vérifie que le contenu correspond à l'objet (une classe rangée dans `procedures/`, deux fichiers identiques entre catégories). Signale-le dans le compte rendu, rubrique `Sources`.

### `table.xlsx` et `donnees.xlsx`

`table.xlsx` décrit les rubriques : `Rubrique / Index`, `Type`, `Taille`, `Type de clé`. `donnees.xlsx` donne les enregistrements, avec `N° Enr.` en première colonne. Lis-les avec `.claude/scripts/xlsx.sh <fichier> [rangées max]` : 50 rangées par défaut, demande-en plus pour compter des valeurs.

## HFSQL : fichiers et rubriques

| Notion WinDev | Sens | Équivalent cible |
|---|---|---|
| Fichier | Table | Entité / table |
| Rubrique | Colonne | Colonne |
| Identifiant automatique | Clé primaire auto-incrémentée | `id` généré |
| Clé unique | Index unique | Contrainte d'unicité |
| Clé avec doublon | Index non unique, pour rechercher ou trier | Index |
| Clé composée (`Chaîne binaire`, ex. `CODPROF+RAIS`) | Index sur plusieurs rubriques, sans donnée propre | Index composite, pas de colonne |
| Texte de taille N | Chaîne **complétée par des espaces** à N caractères | `varchar(N)`, valeurs à nettoyer (`trim`) à la reprise |
| Date (8) | `AAAAMMJJ` stocké en texte | `date` |
| Monétaire | Décimal à 4 décimales | `numeric` |
| Entier non signé 1 | Petit code (souvent une énumération) | Enum ou petite table de référence |

Les relations ne sont pas déclarées comme clés étrangères : elles se déduisent d'une rubrique de même nom dans deux fichiers (`CODFAM` dans `CLIENT` et `FAMILLE`), ou d'une lecture `HLitRecherche(<fichier>, <clé>, <valeur d'un autre fichier>)`. Une relation ainsi déduite est **[déduit]**.

Un préfixe court devant une rubrique (`BE.RAIS`, `DS.NDOS`) désigne un fichier : c'est son abréviation dans l'analyse, ou un alias. Établis la correspondance d'après les rubriques et note-la dans la fiche.

## Fonctions à reconnaître

**Accès aux données**

- `HLitPremier`, `HLitSuivant`, `HLitDernier`, `HLitPrécédent` : parcours selon une clé ; `HEnDehors()` vrai en fin de parcours.
- `HLitRecherche`, `HLitRecherchePremier` : recherche sur une clé ; `HTrouve()` dit si la recherche a abouti. Sans `HTrouve()` après, l'enregistrement en mémoire est celui d'avant : source fréquente d'anomalie.
- `HAjoute`, `HModifie`, `HSupprime` : écriture ; `HRaz` : remise à blanc du buffer.
- `HFiltre`, `HDésactiveFiltre`, `HExécuteRequête` : filtrage et requêtes (requêtes de l'analyse `REQ_*` ou SQL en chaîne).
- `FichierVersEcran` / `EcranVersFichier` : copient le buffer du fichier dans les champs **liés**, et inversement. Un champ lié se charge et s'enregistre sans une ligne de code : seule l'export PDF (liaison fichier) le révèle.
- `FichierVersTable`, `TableAffiche` : remplissage d'une table (grille) liée à un fichier.

**Fenêtres et navigation**

- `Ouvre(F, p1, …)` : ouverture **modale**. La fenêtre appelée renvoie une valeur par `Ferme(F, valeur)` ou par ses paramètres.
- `OuvreFille`, `OuvreSoeur` : ouverture non modale ; `Ferme()` ferme la fenêtre courante.
- Les paramètres d'une procédure ou d'une fenêtre passent **par référence** sauf mention `LOCAL` : une fenêtre renvoie ainsi un résultat à l'appelant en modifiant un paramètre.
- La déclaration `procédure <NOM_FENETRE>(p1, p2)` dans les déclarations globales donne les paramètres de la fenêtre ; les blocs `global` et `local` qui suivent déclarent ses variables.

**Champs et saisie**

- `MoiMême` : le champ courant ; `MaFenêtre` : la fenêtre courante.
- Propriétés : `..Valeur`, `..Libellé`, `..Visible`, `..Etat` (`Actif`, `Grisé`, `Inactif`), `..Couleur`, `..ValeurAffichée`.
- Une combo ou un sélecteur lié stocke l'**indice** (1 à N) de la ligne choisie, sauf si `gLien` ou une valeur renvoyée est définie : vérifie-le dans l'export et, si possible, dans `donnees.xlsx`.
- `ListeAjoute`, `ListeSupprime`, `ListeCherche` : contenu d'une liste ou d'une combo remplie par code.
- `RepriseSaisie(champ)` : remet le curseur sur un champ et **arrête** le traitement en cours. C'est la marque d'un contrôle bloquant.
- `Info`, `Erreur` : message bloquant ; `OuiNon`, `Confirmer`, `Dialogue` : question à l'utilisateur. Leur texte est le message d'une règle de gestion.

**États d'impression**

- Lancés par `iImprimeEtat(E, p1, …)`, après `iAperçu` ou `iDestination` (aperçu, imprimante, PDF).
- La source de données est un fichier, une requête, une variable ou un code de lecture « manuel » ; les paramètres arrivent par la déclaration `procédure <NOM_ETAT>(…)`.
- Blocs : Début de document, Haut de page, Haut de rupture, Corps, Bas de rupture, Pied de page, Fin de document. Le code d'un bloc s'exécute à chaque impression du bloc : un code dans le Corps s'exécute par enregistrement.

**Classes**

- `<Nom> est une Classe … fin` déclare les membres ; `Constructeur` et `Destructeur` initialisent et libèrent ; `procédure <Classe>::<Méthode>(…)` définit une méthode.
- `:membre` désigne un membre de l'objet courant, dans une méthode.
- Une classe s'instancie par `o est un <Classe>`. Cherche ses instanciations dans les autres sources pour savoir qui l'utilise.

**Fichiers externes** : `fOuvre`, `fLitLigne`, `fEcrit`, `fFerme`, `fCrée` (fichiers texte : EDI, imports). `zip*` et `Crypte` / `Décrypte` (compression, chiffrement). La structure exacte d'un fichier produit (positions, longueurs, enregistrements) est une donnée métier : documente-la champ par champ.

## Ce qui ne passe pas dans la cible

À documenter en anomalie ou en piste, jamais en règle de gestion : la compatibilité ascendante (`// Pour compatibilité 5.5`, `MoiMême..Visible=Vrai` à l'ouverture), les chemins de fichiers locaux ou réseau (`Y:\…`, `fRepExe()`), l'aide en ligne `.chm` (`WHelp`), les contournements d'affichage, et les états modaux qui n'existent que parce que le client lourd est mono-poste.
