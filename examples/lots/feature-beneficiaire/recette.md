# Recette du lot feature-dossiers

Label : `feature-dossiers` · Généré le 2026-11-25

## #14 Campagne et boîte « À propos »

### #17 Module de campagne et millésime affiché

**Millésime affiché**
Prérequis : utilisateur connecté, un site
- ⬜ Ouvrir l'application sur l'accueil
- ⬜ Attendu : la barre latérale affiche « Millésime 2025 (Déclarations en 2026) »

### #18 Boîte « À propos »

**Ouvrir la boîte À propos**
Prérequis : utilisateur connecté
- ⬜ Ouvrir le menu utilisateur, choisir « À propos »
- ⬜ Attendu : coordonnées d'API-COMTAT SAS, lien vers www.apicomtat.fr et version de l'application ; pas de description ni de copyright (décision agent : source absente dans la version web) ; « Fermer » ferme la boîte

## #15 Fiche d'un dossier : numéro, identité, adresse et exercice

### #19 Numéro de dossier saisi, unique et affiché

**Créer un dossier numéroté**
Prérequis : utilisateur connecté, un dossier n° 715 sur le site
- ⬜ Créer un dossier, saisir le numéro 715 puis quitter le champ
- ⬜ Attendu : « Ce dossier existe déjà, il s'agit de : <raison sociale du 715> » sous le numéro
- ⬜ Saisir 716, compléter et enregistrer
- ⬜ Attendu : la page du dossier s'ouvre (décision agent : comportement du boilerplate, l'original restait sur la liste) et son en-tête affiche « Dossier n° 716 »

**Numéro figé**
Prérequis : le dossier 716
- ⬜ Ouvrir « Mettre à jour le dossier »
- ⬜ Attendu : le numéro est affiché en lecture seule

### #21 Identité et options déclaratives du dossier

**Contrôles de l'identité**
Prérequis : utilisateur connecté
- ⬜ Créer un dossier avec un SIRET de 13 caractères et sans code APE
- ⬜ Attendu : « N° de SIRET incomplet » et « Code APE obligatoire » sur leurs champs ; un SIRET de 14 lettres passe (comportement d'origine, à reproduire)

**Cases d'assujettissement et procédure prévue**
Prérequis : utilisateur connecté
- ⬜ Créer un dossier : les deux cases sont cochées ; décocher « assujettie » ; choisir la procédure « TDS-Normes » (décision agent : champ ajouté, absent de la fiche d'origine) ; enregistrer puis rouvrir
- ⬜ Attendu : « déposée par l'entreprise » est décochée, la procédure vaut « TDS-Normes », le libellé du SIRET au 31/12 porte 2024

### #22 Adresse du dossier

**Code postal qui remplit la commune**
Prérequis : utilisateur connecté, répertoire des communes chargé
- ⬜ Dans la fiche, saisir le code postal 84200, bureau distributeur vide, puis quitter le champ
- ⬜ Attendu : bureau distributeur, code et nom de commune remplis avec Carpentras ; sans code postal ni bureau distributeur, l'enregistrement est refusé avec « Code postal obligatoire », « Bureau distributeur obligatoire »

**Commune corse**
Prérequis : utilisateur connecté
- ⬜ Choisir dans le champ Commune une commune de Corse-du-Sud, enregistrer
- ⬜ Attendu : le dossier s'enregistre avec un code commune `2A…` (décision agent : pas de règle « chiffres »)

### #23 Date de clôture et exercice comptable

**Clôture oubliée**
Prérequis : utilisateur connecté
- ⬜ Enregistrer un dossier sans date de clôture, répondre *Non*, puis enregistrer à nouveau et répondre *Oui*
- ⬜ Attendu : la question « Vous n'avez pas renseigné la date de clôture d'exercice. Voulez-vous quand même continuer ? » s'affiche les deux fois ; *Non* n'enregistre rien, *Oui* enregistre sans clôture

**Clôture invalide**
Prérequis : utilisateur connecté
- ⬜ Saisir la clôture 31/02, enregistrer ; puis 31/12 et un exercice 01/04 – 31/03
- ⬜ Attendu : « date de clôture ou erronée » pour 31/02 (message d'origine tel quel) ; 31/12, 01/04 et 31/03 se réaffichent à la réouverture

### #26 Reprise des dossiers depuis WinDev

**Reprise des dossiers réels**
Prérequis : administrateur, fichier de reprise des dossiers WinDev
- ⬜ Importer le fichier, puis l'importer une seconde fois
- ⬜ Attendu : les dossiers sont créés avec numéro, adresse, SIRET, clôture et procédure, sans espaces de complément ni nature de voie `0` ; le second import n'en crée aucun

## #16 Liste des dossiers : colonnes, filtre d'état et préférences

### #20 Filtre d'état de la liste des dossiers

**Dossiers en sommeil masqués**
Prérequis : un dossier actif et un dossier en sommeil
- ⬜ Ouvrir « Tous les dossiers du site », puis choisir « Que les dossiers en sommeil ou radiés »
- ⬜ Attendu : seul le dossier actif apparaît d'abord ; ensuite seul le dossier en sommeil

### #24 Colonnes, recherche et tri de la liste des dossiers

**Colonnes et tri**
Prérequis : plusieurs dossiers avec adresse
- ⬜ Ouvrir « Tous les dossiers du site », cliquer sur le titre « Code », puis chercher une partie d'un bureau distributeur
- ⬜ Attendu : colonnes Code, Dossier, Bureau distributeur, Statut ; tri par numéro ; la recherche ne garde que les dossiers de ce bureau

### #25 Ordre d'affichage et filtres mémorisés en préférences

**Ordre préféré et filtre repris**
Prérequis : plusieurs dossiers
- ⬜ Dans les préférences, choisir « Ordre d'affichage des sociétés par : Code ou numéro » ; sur la liste, choisir « Tous les dossiers » ; quitter puis revenir sur l'accueil
- ⬜ Attendu : la liste s'ouvre triée par numéro, avec « Tous les dossiers »
