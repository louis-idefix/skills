# État du lot feature-dossiers

Label : `feature-dossiers` · Généré le 2026-11-25
Lots amont : feature-referentiels

## Corrections et features

### #14 Campagne et boîte « À propos »
Points : Lancement et menu principal 1, 8 ; À propos 1, 2
- ⬜ #17 Module de campagne et millésime affiché
- ⬜ #18 Boîte « À propos »

### #15 Fiche d'un dossier : numéro, identité, adresse et exercice
Points : Données 1, 2, 3, 4, 5, 6, 9, 12 ; Lancement et menu principal 5 ; Dossier courant 6 ; Fiche d'un dossier 1, 2, 3, 4, 5, 6, 7, 8, 10, 11
- ⬜ #19 Numéro de dossier saisi, unique et affiché
- ⬜ #21 Identité et options déclaratives du dossier — bloqué par #19, #17, #9 (feature-referentiels)
- ⬜ #22 Adresse du dossier — bloqué par #21, #12, #10 (feature-referentiels)
- ⬜ #23 Date de clôture et exercice comptable — bloqué par #21
- ⬜ #26 Reprise des dossiers depuis WinDev — bloqué par #22, #23

### #16 Liste des dossiers : colonnes, filtre d'état et préférences
Points : Données 7 ; Liste des dossiers 1, 2, 4, 5, 6, 7 ; Préférences 1
- ⬜ #20 Filtre d'état de la liste des dossiers
- ⬜ #24 Colonnes, recherche et tri de la liste des dossiers — bloqué par #19, #22
- ⬜ #25 Ordre d'affichage et filtres mémorisés en préférences — bloqué par #24, #20

## Diagnostics et bugs

## Écartés

- Données 8 : dernier millésime déclaré, lu par aucun écran ni aucune règle (cadrage « Données conservées sans écran », « Fichier d'échange »)
- Données 10 : données de l'ancienne déclaration des salaires (cadrage « Données conservées sans écran »)
- Données 11 : signataire, visa, « déclaration envoyée » (cadrage « Données conservées sans écran »)
- Lancement et menu principal 2 : menu principal remplacé par la navigation du boilerplate (cadrage « Navigation : menu principal »)
- Lancement et menu principal 3 : menus grisés sans dossier, fonctions d'un dossier dans sa page (cadrage « Dossier courant »)
- Lancement et menu principal 4 : réouverture du menu après une option (cadrage « Navigation : menu principal »)
- Lancement et menu principal 6 : licence (cadrage « Licence, version d'évaluation, télédéclaration par API »)
- Lancement et menu principal 7 : version d'évaluation (cadrage « Licence… »)
- Lancement et menu principal 9 : fermeture de l'application, propre au client lourd
- Liste des dossiers 3 : filtre par collaborateur, remplacé par « Tous / Les miens » (cadrage « Collaborateur »)
- Liste des dossiers 8 : remise à zéro des zones d'impression, effet de bord du client lourd
- Dossier courant 1 à 5 : sélection, réservation, « réessayer ? », arrêt de l'application (cadrage « Dossier courant », « Accès concurrent entre postes »)
- Fiche d'un dossier 9 : contrôle du code type de fichier des salaires (cadrage « Données conservées sans écran »)
- Suppression d'un dossier 1 : pas de suppression de dossier pour le moment (cadrage « Suppressions en cascade et intégrité référentielle »)
- Mot de passe d'un dossier 1 : mot de passe abandonné (cadrage « Mot de passe d'un dossier »)
- Préférences 2 : validation de la fenêtre « Divers », le SIREN va aux réglages du site (cadrage « Réglages du site »)
- Candidats à écarter : archives par millésime, lancement par un applicatif externe, données de l'ancienne déclaration des salaires, notice DGI 2460, fonctions du poste client, code mort, particularités du client lourd

## Tests rouges hors spec
