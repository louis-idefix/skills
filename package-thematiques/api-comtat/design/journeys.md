# Parcours de référence

Annexe de `DESIGN.md`. Un parcours nouveau suit le même enchaînement que le plus proche de ceux-ci.

**Entrer dans l'application.** L'utilisateur arrive toujours **par le portail** : pas d'écran de
connexion dans l'application. Token absent ou expiré : rebond silencieux vers le portail, puis retour sur
la page demandée (même site). Pas d'accès au logiciel : le portail affiche l'erreur. Pendant le premier
chargement : écran « Chargement » (`app/loading.tsx`).

**Retrouver un dossier**, trois chemins, du plus rapide au plus complet :

1. sidebar : dossiers suivis, filtrables, de A à Z ;
2. palette **Ctrl K / ⌘K** (bouton « Rechercher un dossier » de la nav du haut), sur toutes les pages :
   sans saisie les derniers ouverts, avec saisie la recherche du backend ; flèches, Entrée, Échap ;
3. accueil : cartes « Récemment ouverts », puis tables suivis / tous (recherche, filtres, tri).

Suivre un dossier (« Suivre » / « Suivi ») l'ajoute à la sidebar ; ne plus le suivre propose « Annuler »
dans le toast.

**Créer un dossier.** « Nouveau dossier » (accueil) ou « + » de la sidebar → grande modale à deux
colonnes (Informations / Options) → « Créer le dossier » → toast « Dossier créé » et **ouverture
directe** du dossier. Règle générale : un objet créé s'ouvre ou s'affiche aussitôt, l'utilisateur n'a
pas à le chercher.

**Travailler dans un dossier.** En-tête : surtitre « Dossier », nom, badges d'état (masqué, statut,
manque à compléter), ligne de méta (création, propriétaire, n° d'origine), actions à droite (import
global, « Mettre à jour le dossier »). Dessous, les sections métier : chacune a son titre, ses boutons
(import puis ajout) et sa table. Ajouter, modifier, supprimer se font depuis la section, sans quitter la
page ; la page se rafraîchit seule après chaque écriture.

**Supprimer.** Icône corbeille de la ligne → confirmation « Supprimer {objet} ? » qui dit ce qui sera
perdu → « Supprimer ». Le focus part sur « Annuler ».

**Importer un fichier.** Bouton import (icône `Upload`) de la section → modale « Importer des X » : une
phrase d'aide, « Colonnes attendues » dépliables, choix du fichier `.xlsx` (2 Mo au plus) → « Importer ».
Succès : toast « N salariés importés ». Lignes ignorées ou fichier refusé : rapport ligne par ligne dans
la modale, qui reste ouverte. Modale commune : `features/core/import/import-file-dialog.tsx`.

**Calculer.** « Nouveau calcul » → grande modale de paramètres (reprise possible du dernier calcul) →
« Calculer » donne un **aperçu** → « Enregistrer » le conserve (toast « Calcul enregistré »). Changer un
paramètre rend le résultat périmé : alerte « Résultat plus à jour », « Enregistrer » désactivé jusqu'au
prochain « Calculer ». Les avertissements du calcul (salariés exclus, données manquantes) s'affichent
dans une alerte « À vérifier », sans bloquer.

**Consulter un résultat.** Icônes de la ligne du calcul (détail, analyse…) → grande modale : résumé des
paramètres, table de résultat avec totaux, « Télécharger en PDF » dans le pied.

**Saisir dans une grille.** Grilles de valeurs (barèmes, droits acquis) : saisie cellule par cellule,
**enregistrement automatique** 1 s après la dernière frappe, indicateur d'état, pas de bouton
« Enregistrer ».

**Régler son compte.** Avatar (nav du haut) → email, « Retour au portail », thème clair / sombre,
« Contacter le support ». Préférences générales : entrée de la sidebar.
