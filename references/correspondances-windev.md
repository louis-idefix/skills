---
metadata:
  version: 1.1.0
---

# Correspondances WinDev → boilerplate

Le **catalogue** des règles de portage valables pour toute application WinDev reprise dans le boilerplate. Il ne contient aucun métier : seulement des **motifs**, c'est-à-dire des comportements qui tiennent au client lourd WinDev ou à HFSQL, et ce qu'ils deviennent dans le boilerplate.

Le catalogue de référence vit dans `api_comtat_boilerplate`. Chaque projet en a une copie, qu'enrichit `/cadrer-reverse` : une entrée ajoutée ici part aussi en remontée dans `docs/lots/boilerplate.md`, de type `correspondance`.

`/cadrer-reverse` et `frame-lot --reverse` appliquent une entrée d'office, sans poser de question. Une application qui s'en écarte le décide dans son cadrage : c'est une **exception**, écrite dans son `cadrage.md`, et l'entrée reste inchangée.

Une entrée, ajoutée en fin de fichier :

```markdown
## <Motif>
Reconnaître : <comment le repérer dans un lot : vocabulaire, anomalie type>
Règle : <ce qu'il devient dans le boilerplate>
Raison : <pourquoi cette règle>
```

Une entrée ne nomme aucune application : ni son nom, ni ses fenêtres, ni ses tables. Elle décrit le motif tel qu'on le retrouve dans n'importe quelle application WinDev.

Un motif n'a qu'une entrée : titres `##` uniques. Quand un lot montre un motif déjà présent, applique son entrée sans la dupliquer. S'il le montre sous une forme que `Reconnaître` ne cite pas, ajoute cette forme à `Reconnaître`.

Pour mettre à jour la copie d'un projet depuis le boilerplate, prends chaque entrée du boilerplate :
- si son titre manque dans la copie, ajoute l'entrée en fin de fichier ;
- si son titre y est déjà et que la Règle diffère, la copie garde la sienne : signale l'écart à l'utilisateur, sans trancher.

## Contexte courant de session
Reconnaître : un enregistrement « courant » choisi au lancement ou dans une liste et gardé en mémoire pour la session (variable globale, identifiant en mémoire), des fonctions grisées ou cachées « sans X sélectionné », un avertissement dans le titre, une réservation de l'enregistrement par poste.
Règle : la mécanique du boilerplate s'applique telle quelle. L'application s'ouvre sur l'accueil, où l'utilisateur choisit un dossier, et le contexte courant est celui de l'URL (`/folders/[id]`). Les fonctions qui en dépendent sont des pages sous ce chemin, qu'on n'atteint pas sans lui, et les fonctions multi-dossiers restent hors dossier. Il n'y a plus d'état « sans sélection », ni de choix forcé au lancement, ni de réservation par poste.
Raison : le web porte le contexte dans l'URL, ce qui permet plusieurs onglets, des liens partageables et aucun état caché. La mécanique existe déjà dans le boilerplate.

## Mot de passe d'enregistrement
Reconnaître : un mot de passe court rangé dans une rubrique de l'enregistrement (souvent en clair, parfois exporté), demandé avant de sélectionner, modifier, supprimer ou exporter cet enregistrement.
Règle : il n'est pas repris. La protection passe par les droits d'accès du boilerplate (propriétaire, partage, visibilité).
Raison : un secret en clair partagé par tous n'est pas une sécurité, et les droits d'accès couvrent le besoin.

## Écrans dupliqués par millésime
Reconnaître : des fenêtres ou des procédures suffixées par une année (`xxx_2025`) et recopiées chaque année, des options de menu « archives », un millésime et des constantes réglementaires figés dans le code ou tirés du nom de la fenêtre.
Règle : chaque traitement a une seule implémentation. Les constantes d'une campagne sont réunies dans un module unique du code, mis à jour par une livraison à chaque campagne, et les copies des années passées ne sont pas reprises.
Raison : une copie par année multiplie le code à maintenir et les écarts entre versions, alors qu'un module unique rend chaque changement de campagne visible et vérifiable.

## Menu principal et barre de boutons
Reconnaître : une fenêtre de menu principal (menus déroulants, barre de boutons), des options grisées selon le contexte, un menu qui se rouvre après une option, des liens vers l'aide en ligne, la configuration de l'imprimante ou le fenêtrage.
Règle : les fonctions d'un dossier deviennent des sections de la page du dossier. Les fonctions multi-dossiers et les référentiels deviennent des entrées de la barre latérale, et les réglages une page de paramètres. Aide en ligne, fenêtrage, configuration de l'imprimante et réouverture du menu ne sont pas repris.
Raison : la navigation du boilerplate porte déjà le contexte du dossier, et un menu modal de client lourd n'a pas d'équivalent sur le web.

## Données conservées sans écran
Reconnaître : des rubriques qu'aucune fenêtre ne saisit, écrites seulement par un import, un fichier d'échange ou une ancienne version, et des tables livrées remplies ou jamais lues (« réindexée par la réorganisation seulement »).
Règle : une rubrique qu'aucune règle ni aucune sortie ne lit n'est pas reprise. Une rubrique lue est reprise, écrite par la reprise des données, et son lot décide si elle gagne un écran ou si la règle qui la lit tombe.
Raison : reprendre ce que rien ne lit charge le modèle sans effet, alors qu'écarter ce qu'une sortie lit change le résultat.

## Chaînes complétées d'espaces
Reconnaître : des comparaisons « sans les espaces », des valeurs vides stockées sous forme d'espaces, une troncature silencieuse à la taille de la rubrique, un libellé complété pour l'affichage, des procédures de nettoyage de caractères avant l'écriture d'un fichier.
Règle : les textes sont stockés sans espaces de bord (`trim` à la validation), et un texte vide vaut `null`. Aucune limite de longueur n'est posée, ni en base ni à la saisie. Le cadrage à longueur fixe, la troncature et le nettoyage des caractères ne se font qu'à l'écriture d'un fichier, par une fonction commune.
Raison : les longueurs fixes viennent du stockage HFSQL, pas du métier. Seul un format de fichier impose une longueur.

## Contrôles portés par l'écran seul
Reconnaître : `HGèreDoublon("*",Faux)`, une unicité ou une règle vérifiée par la seule fiche, un import ou un traitement en masse qui écrit sans ces contrôles, une génération qui contrôle plus que la saisie.
Règle : chaque règle est portée par le back, dans le schéma de validation de l'entité, commun à toutes les voies d'écriture (saisie, import, traitements). L'unicité devient une contrainte de la base, et le front reflète ces règles. La reprise des données signale ce qui les viole.
Raison : une règle contournable par une autre voie d'écriture ne garantit rien.

## Écritures sans transaction
Reconnaître : `HSurErreur("*",hErrTout,"")`, des `HAjoute`, `HModifie` ou `HSupprime` dont le retour n'est pas testé, des cascades ou des traitements en masse qui peuvent s'arrêter à moitié.
Règle : chaque opération métier s'exécute dans une transaction, entière ou pas du tout, et toute erreur remonte à l'utilisateur par le mécanisme d'erreurs du boilerplate.
Raison : un échec silencieux ou une opération à moitié faite laisse des données incohérentes que personne ne voit.

## Réservation d'enregistrement et accès multi-poste
Reconnaître : « Ressources utilisées par un autre utilisateur, voulez-vous réessayer ? », une surcouche d'accès qui réessaie sur un enregistrement bloqué, une réservation (`hBlocage`) jamais levée, le dernier enregistrement qui l'emporte.
Règle : rien n'est réservé. Le dernier enregistrement l'emporte, comme partout dans le boilerplate, qui n'a pas de verrouillage optimiste. Les compteurs s'incrémentent de façon atomique, en une seule requête, dans la transaction de l'opération (voir « Écritures sans transaction »). Une application qui doit protéger une fiche de l'écrasement le décide dans son cadrage : c'est une exception.
Raison : une réservation pessimiste n'a pas de sens sur le web, où une session peut s'abandonner sans libérer quoi que ce soit. Le verrouillage optimiste n'est pas encore dans le boilerplate : cette entrée changera quand il y entrera.

## Fenêtre modale de sélection
Reconnaître : une liste de gestion rouverte en mode sélection (paramètre de mode, bouton *Sélection*, double-clic), une loupe ou un bouton « + » à côté d'un champ, une valeur lue dans « l'enregistrement courant » après la fermeture.
Règle : le choix se fait dans un champ `Combobox` avec recherche côté serveur, qui rend explicitement la valeur choisie. Créer depuis le champ ouvre le dialog de création et sélectionne l'élément créé. Modifier et supprimer restent sur la page du référentiel.
Raison : le champ de recherche remplace la fenêtre modale empilée et supprime le passage de valeur par un état partagé.

## Recherche par positionnement et recherche générique
Reconnaître : une recherche qui se positionne sur la ligne la plus proche au lieu de filtrer, `HLitRecherche` sans `hIdentique` (« commence par ») qui sert aussi de contrôle exact, un filtre construit par concaténation, une valeur « Tous » placée en tête par un espace.
Règle : les listes suivent la charte des tables du boilerplate. La recherche filtre (« contient », insensible à la casse), on trie par colonne, et l'ordre initial est celui de l'original. Les filtres sont des paramètres de requête traités côté serveur, et une recherche qui sert de contrôle se fait par égalité stricte.
Raison : une recherche générique utilisée comme contrôle exact trouve de faux doublons, et une condition construite par concaténation casse sur une apostrophe.

## Retours et saisie du client lourd
Reconnaître : un bip, un message en couleur dans la barre de message, un curseur replacé sur le champ, des masques de saisie (majuscules, chiffres), une question d'*Annuler* dont le *Oui* ramène sans enregistrer, une fermeture par la croix, l'aide F1, un affichage « compatibilité 5.5 », un sablier.
Règle : on est le miroir de l'original sur les fonctionnalités métier (messages, contrôles, valeurs par défaut), avec le rendu visuel du boilerplate. Une erreur s'affiche sur son champ à la validation par le back, un masque devient une règle de format, et les boutons reflètent les permissions et l'état rendus par le back. Le reste n'est pas repris.
Raison : ces retours tiennent au client lourd, pas au métier, et le boilerplate a ses propres conventions d'interface.

## Typage HFSQL et valeurs codées
Reconnaître : des identifiants automatiques de 4 ou 8 octets, des oui/non tantôt booléens tantôt entiers `0`/`1`, des codes saisis dans des champs numériques (zéro initial perdu), des montants qui débordent, des listes codées en dur (1/2, 0 à 6), des sentinelles (« (Aucun) » = 0).
Règle : le modèle suit PostgreSQL et les conventions du boilerplate. Les identifiants sont des uuid, les oui/non des booléens, les codes du texte, les listes codées des enums nommés, et `null` remplace les sentinelles. Aucune colonne n'a de contrainte de longueur. Les codes de l'original restent définis là où un fichier émis ou la reprise des données en a besoin.
Raison : ces choix viennent des limites de HFSQL, et les reproduire importerait leurs défauts.

## Fichiers écrits sur le poste
Reconnaître : un sélecteur de répertoire, un fichier écrit dans le répertoire courant ou sur `C:\` et laissé sur le disque, un programme externe lancé sur le poste (`gpg.exe`), un PDF ouvert dans l'application associée, un export Excel par le menu contextuel d'une table.
Règle : le serveur produit le fichier (compression et chiffrement compris, avec une bibliothèque côté serveur), et l'utilisateur le télécharge. L'export Excel d'une table devient un export xlsx côté serveur.
Raison : le navigateur n'a pas accès au disque du poste, et le serveur garantit le même résultat pour tous.

## Impression par état WinDev
Reconnaître : un état WinDev, avec un choix de sortie (imprimante, aperçu, PDF), la configuration de l'imprimante, des filtres lus directement dans la fenêtre ouverte.
Règle : chaque impression devient un PDF produit par le serveur (`renderPdf`), à partir de paramètres explicites, puis téléchargé. Son contenu (colonnes, totaux, regroupements) reproduit l'original, et l'impression papier passe par le navigateur.
Raison : le PDF serveur remplace l'imprimante du poste, et des paramètres explicites rendent l'état indépendant de l'écran.

## Envoi d'e-mail par la messagerie du poste
Reconnaître : Simple MAPI, OLE Outlook, MS Exchange, `MAPI32.DLL`, un choix de la méthode d'envoi dans les paramètres, un résultat d'envoi non testé.
Règle : le serveur envoie l'e-mail, avec un service d'envoi réglé par l'environnement, et un échec d'envoi est signalé. Pièce jointe, objet, texte et e-mail de test sont gardés, et le choix de la méthode disparaît.
Raison : le client de messagerie du poste n'est pas joignable depuis le web.

## Fichier d'échange entre installations
Reconnaître : un export puis un import d'enregistrements complets dans un fichier texte maison (tabulé, en-tête de version), pour passer des données d'une installation à une autre, avec renumérotation ou fusion à l'import.
Règle : il n'est pas repris, puisque l'application hébergée n'a qu'une base par site. La reprise initiale des données WinDev passe par l'import Excel du core, une définition par entité, et réutilise la logique de fusion de l'import d'origine.
Raison : sans installations séparées, l'échange n'a plus d'objet, et l'import du core couvre la reprise.

## Import d'un fichier texte tiré d'Excel
Reconnaître : une feuille Excel « enregistrée en texte » (tabulé), choisie dans un sélecteur de fichiers du poste, lue ligne par ligne, un import partiel en cas d'erreur.
Règle : le fichier .xlsx se lit directement avec l'import du core, avec les colonnes et les règles métier de l'original. L'import est accepté ou refusé en entier, avec les erreurs signalées par colonne.
Raison : l'export intermédiaire en texte n'existait que pour la lecture en WinDev, et l'import tout ou rien évite les reprises partielles.

## Utilitaires de base
Reconnaître : un menu *Utilitaires* qui propose la sauvegarde ou la restauration de la base (archive `.wdz`), la réorganisation (réindexation, compactage) des fichiers HFSQL, une sauvegarde proposée à la fermeture, une réorganisation enchaînée après un traitement.
Règle : ces fonctions ne sont pas reprises, puisque la base hébergée a son propre entretien. Un traitement métier du même menu, comme une purge, reste dans son lot.
Raison : ces fonctions sont propres à WinDev et à HFSQL.
