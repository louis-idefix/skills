# Découpage en fonctionnalités

Treize fonctionnalités, des référentiels au suivi des retours de dépôt. Une fonctionnalité dépend seulement de celles qui la précèdent. Quand une fenêtre d'une fonctionnalité amont agit sur une table qui n'existe qu'en aval (supprimer un dossier supprime aussi ses honoraires), la règle est portée par la fonctionnalité aval : c'est la ligne « Reprend ». Le graphe reste ainsi sans cycle.

## Ordre des lots

1. `feature-referentiels` — aucune dépendance
2. `feature-beneficiaires` — après feature-referentiels
3. `feature-dossiers` — après feature-referentiels
4. `feature-etablissements` — après feature-dossiers, feature-referentiels
5. `feature-honoraires` — après feature-beneficiaires, feature-etablissements
6. `feature-traitements-honoraires` — après feature-honoraires
7. `feature-suivi-declarations` — après feature-dossiers, feature-honoraires
8. `feature-editions` — après feature-honoraires, feature-suivi-declarations
9. `feature-declaration-tdbilateral` — après feature-honoraires, feature-suivi-declarations
10. `feature-parametrage-edi` — après feature-dossiers (option EDI API de la licence)
11. `feature-generation-edi` — après feature-parametrage-edi, feature-honoraires, feature-suivi-declarations
12. `feature-retours-edi-api` — après feature-generation-edi
13. `feature-echange-dossiers` — après feature-honoraires, feature-suivi-declarations

## feature-referentiels : Communes, pays et codes d'adresse

L'utilisateur consulte et tient le répertoire des communes (pays étrangers compris), et y choisit une commune pour remplir une adresse. Les départements et les natures de voie sont des tables de codes livrées remplies, lues par les adresses et par la déclaration EDI.

- Objets : fenêtre [SELCP](../fenetres/SELCP/fiche.md), fenêtre [SELCP1](../fenetres/SELCP1/fiche.md), table [INSEE](../schemas/INSEE/fiche.md), table [DEPAR](../schemas/DEPAR/fiche.md), table [CODEVOIE](../schemas/CODEVOIE/fiche.md), table [PAYS](../schemas/PAYS/fiche.md), table [CODEMP](../schemas/CODEMP/fiche.md)
- Dépend de : aucune
- Candidats à écarter : table PAYS, qu'aucun code ne lit ni n'écrit (le pays vit dans INSEE, `DEPT = "99"`) ; table CODEMP, référentiel des emplois des salariés, qu'aucun code ne lit ni n'écrit ; le rechargement du référentiel depuis un fichier n'existe que dans recup_INSEE et recup_Pays_INSEE, outils non atteints (« Code mort »), repêchables si la nouvelle version doit recharger les communes
- Absents : données de CODEVOIE et DEPAR (contenu réel inconnu, `donnees.xlsx` à réexporter)

## feature-beneficiaires : Bénéficiaires d'honoraires et leurs professions

L'utilisateur tient le fichier des bénéficiaires, commun à tous les dossiers : personne physique ou morale, adresse française ou étrangère, profession, SIRET, type d'honoraires usuel. Il les recherche par nom, code postal ou bureau distributeur, les filtre par profession, et reclasse tous les bénéficiaires d'une profession vers une autre. Il tient aussi la liste des professions ou qualités des bénéficiaires : création avec code proposé, modification du libellé (recopié dans les bénéficiaires), suppression refusée pour une profession utilisée.

- Objets : fenêtre [BENEF_FEN](../fenetres/BENEF_FEN/fiche.md), fenêtre [BENEF1](../fenetres/BENEF1/fiche.md), fenêtre [PROFES_RECLAS](../fenetres/PROFES_RECLAS/fiche.md), table [BENEF](../schemas/BENEF/fiche.md), fenêtre [PROFES_FEN](../fenetres/PROFES_FEN/fiche.md), fenêtre [PROFES1](../fenetres/PROFES1/fiche.md), table [PROFES](../schemas/PROFES/fiche.md)
- Dépend de : feature-referentiels (INSEE, CODEVOIE, SELCP)
- Décision : ancienne feature-professions fusionnée ici le 2026-11-25 (validation du découpage) — trois de ses règles portaient déjà sur les bénéficiaires
- Reporté vers feature-honoraires : le refus de supprimer un bénéficiaire qui a des honoraires et la suppression en cascade par BENEF2 ; le mode sélection de BENEF_FEN (`Gcas` = 2), ouvert depuis la saisie d'une ligne d'honoraires

## feature-dossiers : Dossiers et session de travail

L'utilisateur ouvre l'application, choisit le dossier (l'entreprise déclarante) sur lequel il travaille, et tient la liste des dossiers : création, modification, suppression, filtre par collaborateur et par dossier périmé, mot de passe par dossier. Le menu principal affiche le dossier courant et grise ce qui en exige un ; la licence fixe la version d'évaluation et l'option de télédéclaration par API.

- Objets : fenêtre [MENUGEN](../fenetres/MENUGEN/fiche.md), procédures [code_projet](../procedures/code_projet/fiche.md), fenêtre [DOSSIER_FEN](../fenetres/DOSSIER_FEN/fiche.md), fenêtre [DOSSIER1](../fenetres/DOSSIER1/fiche.md), table [DOSSIER](../schemas/DOSSIER/fiche.md), fenêtre [GAPROPOS](../fenetres/GAPROPOS/fiche.md), fenêtre [IDENTSIG](../fenetres/IDENTSIG/fiche.md) (préférence d'ordre d'affichage des dossiers seulement)
- Dépend de : feature-referentiels (INSEE, CODEVOIE, SELCP)
- Reporté vers feature-etablissements : la création de l'établissement principal enchaînée à la création d'un dossier (DOSSIER1 → ETABL1) ; vers feature-honoraires, feature-echange-dossiers : la suppression en cascade des établissements, honoraires, salariés et actionnariat ; vers feature-retours-edi-api : le bouton de suivi des dépôts par API de DOSSIER_FEN et le choix de la fenêtre de suivi par MENUGEN ; chaque fonctionnalité aval apporte son entrée de menu
- Candidats à écarter : sous-menus d'archives des millésimes 2015 à 2024 (edipap_2015 à 2024, GTDBILAT_2020 à 2024, non exportés) ; lancement par un applicatif externe avec un numéro de dossier en ligne de commande ; rubriques de l'ancienne déclaration des salaires dans DOSSIER (`ANSAL`, `VISSAL`, `DEC_ACTIONNARIAT`), chargées mais jamais relues ; option « Notice DGI 2460 »
- Absents : classe GestionLicence (licence, mise à jour, option EDI API), classe GestionProxy (instanciée, jamais utilisée) ; fenêtre MOTPAS écartée par l'utilisateur, ses appels restent décrits

## feature-etablissements : Établissements du dossier

L'utilisateur tient les établissements de l'entreprise du dossier courant : identité, adresse actuelle et au 1er janvier de l'année précédente, SIRET, désignation de l'établissement principal et de celui qui dépose la déclaration de résultats. Il peut reprendre l'identité de l'entreprise en un clic.

- Objets : fenêtre [ETABL_FEN](../fenetres/ETABL_FEN/fiche.md), fenêtre [ETABL1](../fenetres/ETABL1/fiche.md), table [ETABL](../schemas/ETABL/fiche.md)
- Dépend de : feature-dossiers, feature-referentiels
- Reprend de feature-dossiers : création de l'établissement principal après la création d'un dossier
- Reporté vers feature-honoraires : la suppression des honoraires de l'établissement supprimé
- Candidats à écarter : rubriques liées aux salaires et taxes (`TAUXTAXE`, `ASSTACDA`, `ASSFPC`, `ASSSUPPTA`, `ASSPEEC`, `DEUXDAS`, `ASSTVA`, `CODSRV`), alimentées seulement par l'import ; `VERSSAL` (case de ETABL1, lue par la génération EDI) et `ASSTAX` (lue par EDIARCH et l'EDI) n'en sont pas, corrigé le 2026-11-25 d'après le lot

## feature-honoraires : Saisie des honoraires

L'utilisateur choisit un établissement du dossier courant et un millésime, voit ses lignes d'honoraires, en ajoute, modifie, supprime, pointe ou dépointe « déjà déclaré ». Une ligne ventile le total versé à un bénéficiaire sur 11 natures, avec les modalités des avantages, indemnités et retenues.

- Objets : fenêtre [HONOR_FEN](../fenetres/HONOR_FEN/fiche.md), fenêtre [HONOR1](../fenetres/HONOR1/fiche.md), fenêtre [HONOR3](../fenetres/HONOR3/fiche.md), fenêtre [BENEF2](../fenetres/BENEF2/fiche.md), table [HONOR](../schemas/HONOR/fiche.md)
- Dépend de : feature-beneficiaires (sélection par BENEF_FEN), feature-etablissements, feature-dossiers
- Reprend : refus de supprimer un bénéficiaire qui a des honoraires et suppression en cascade (BENEF_FEN, BENEF2) ; suppression des honoraires avec leur établissement (ETABL_FEN) et avec leur dossier (DOSSIER_FEN)
- Candidats à écarter : devise FRF (la saisie ne propose plus qu'EUR, FRF ne vient que d'anciennes données ou de l'import) ; pointage `DECSAL` « déclarée avec les salaires », jamais posé par la saisie ; éléments 12 à 15 du tableau des montants, jamais saisis

## feature-traitements-honoraires : Traitements en masse des honoraires

L'utilisateur initialise en masse le tableau des honoraires d'un établissement (dépointage, effacement, remise à zéro, reprise des bénéficiaires d'une année sur la suivante), importe des lignes depuis un fichier texte (feuille Excel), et purge les lignes d'une année et des années antérieures, tous dossiers confondus.

- Objets : fenêtre [HONOR2](../fenetres/HONOR2/fiche.md), fenêtre [HONOR_FEN](../fenetres/HONOR_FEN/fiche.md) (traitements d'initialisation), fenêtre [RECUP](../fenetres/RECUP/fiche.md), fenêtre [PURGE_HONORAIRES](../fenetres/PURGE_HONORAIRES/fiche.md), procédures [procedures_globales_de_eddas2](../procedures/procedures_globales_de_eddas2/fiche.md) (`SPC`, `SUPPRIME_CARACTERE_INTERDIT`)
- Dépend de : feature-honoraires, feature-beneficiaires, feature-referentiels (RECUP crée bénéficiaires et professions, cherche la commune)
- Reporté hors périmètre : la réorganisation des fichiers enchaînée après la purge

## feature-suivi-declarations : Suivi des déclarations

L'utilisateur voit, pour chaque dossier actif et un millésime, si des honoraires sont à déclarer et où en est la déclaration (prêt, papier, généré, envoyé, accepté, refusé) ; il filtre la liste, fait avancer les étapes à la main et l'imprime. C'est le suivi du mode classique ; les générations de la déclaration y écrivent l'étape « généré ».

- Objets : fenêtre [EDI_SUIVI_DAS](../fenetres/EDI_SUIVI_DAS/fiche.md), état [E_SUIVI_DAS](../etats/E_SUIVI_DAS/fiche.md), table [EDISUIVI](../schemas/EDISUIVI/fiche.md)
- Dépend de : feature-dossiers, feature-honoraires
- Candidats à écarter : procédure de dépôt N4DS (code 1) du suivi, qu'aucune génération n'écrit (EDISUIVI Q2)
- Absents : documentation technique PDF de l'état E_SUIVI_DAS (source et rubriques imprimées inconnues), « Tous les codes » complet d'EDI_SUIVI_DAS

## feature-editions : Éditions des honoraires et DAS2 papier

L'utilisateur imprime l'édition de contrôle des honoraires d'une année (par établissement et bénéficiaire, avec totaux), consulte et extrait vers Excel le total des honoraires par bénéficiaire, et imprime la liasse papier DAS2 (DAS2-T puis DAS2-I) d'un établissement, en édition totale ou complémentaire, ce qui pointe les lignes éditées et met à jour le suivi.

- Objets : fenêtre [EDIARCH](../fenetres/EDIARCH/fiche.md), fenêtre [RECAPHON](../fenetres/RECAPHON/fiche.md), fenêtre [edipap_2025](../fenetres/edipap_2025/fiche.md), procédures [procedures_2025](../procedures/procedures_2025/fiche.md), procédures [procedures_globales_de_eddas2](../procedures/procedures_globales_de_eddas2/fiche.md) (`CREAPOL`)
- Dépend de : feature-honoraires, feature-etablissements, feature-beneficiaires, feature-suivi-declarations (edipap_2025 écrit EDISUIVI)
- Candidats à écarter : la liasse DAS2 papier elle-même (« La déclaration DAS2 sous forme dématérialisée est obligatoire », elle ne sert plus que de document de contrôle) ; la duplication de la fenêtre et des procédures d'impression à chaque millésime ; les éditions papier des millésimes 2015 à 2024 (non exportées)
- Absents : fenêtres edipap_2015 à edipap_2024 (archives du menu)

## feature-declaration-tdbilateral : Déclaration par TD-bilatéral

L'utilisateur choisit les dossiers à déclarer et génère un fichier unique au format TD-bilatéral (enregistrements fixes de 672 caractères), compressé en GZIP et chiffré avec la clé publique DGFiP, à déposer sur impots.gouv.fr ; en production le suivi passe à « généré » et le compteur d'ordre du millésime avance. Il saisit l'identifiant SIREN ou IDSP du cabinet remettant.

- Objets : fenêtre [GTDBILAT_2025](../fenetres/GTDBILAT_2025/fiche.md), procédures [procedures_globales_de_eddas2](../procedures/procedures_globales_de_eddas2/fiche.md) (`ObtenirNomFichierTdBilateral`, `CompressionFichierTdBilateral`, `ChiffrementFichierTdBilateral`, `IncrementationCompteurOrdre`, `SPC`), fenêtre [IDENTSIG](../fenetres/IDENTSIG/fiche.md), table [CABINET](../schemas/CABINET/fiche.md), table [Millesime_OrdreEDI](../schemas/Millesime_OrdreEDI/fiche.md)
- Dépend de : feature-honoraires, feature-etablissements, feature-beneficiaires, feature-suivi-declarations
- Candidats à écarter : fenêtres TD-bilatéral des millésimes 2020 à 2024 (non exportées) ; duplication de la fenêtre à chaque millésime
- Absents : état EDI_RESUME_HONORAIRES_2020 (rapport d'envoi), fenêtres GTDBILAT_2020 à GTDBILAT_2024

## feature-parametrage-edi : Paramétrage de la télédéclaration EDI

L'utilisateur saisit le cabinet déclarant, le partenaire EDI agréé à qui le fichier est remis, le correspondant responsable et les paramètres de l'e-mail d'envoi, puis envoie un e-mail de test. Avec l'option « EDI API » de la licence, il peut choisir l'éditeur API COMTAT comme partenaire.

- Objets : fenêtre [EDI_PRESTATAIRE](../fenetres/EDI_PRESTATAIRE/fiche.md), table [EDI_PARAM](../schemas/EDI_PARAM/fiche.md), classe [cMapi32](../classes/cMapi32/fiche.md) (e-mail de test)
- Dépend de : feature-dossiers (option « EDI API » de la licence, `TAPIEDI`, posée au lancement par MENUGEN)
- Candidats à écarter : méthodes d'envoi par le client de messagerie du poste (Simple MAPI, OLE Outlook, MS Exchange)

## feature-generation-edi : Génération et envoi de la déclaration EDI DAS2

L'utilisateur choisit les dossiers à télédéclarer pour le millésime ; l'application contrôle les dossiers, établissements et bénéficiaires (relevé d'anomalies), écrit un fichier EDIFACT/EDIFICAS `INFENT` qui les regroupe (un message par dossier : identification, totaux par établissement, détail par bénéficiaire) et passe le suivi à « généré ». Le fichier a deux formes : avec enveloppe d'interchange pour un partenaire EDI (mode classique), sans enveloppe pour la télédéclaration par API. Une fois le fichier généré, l'application le transmet : en mode classique, par e-mail au partenaire EDI agréé si le paramétrage le demande ; en télédéclaration par API, au service de l'éditeur, après avoir vérifié les dépôts déjà faits et dans la limite du compteur de déclarations de la licence.

- Objets : fenêtre [EDIDAS_2025](../fenetres/EDIDAS_2025/fiche.md), classe [cDASEDI](../classes/cDASEDI/fiche.md), classe [cDasEDIApi](../classes/cDasEDIApi/fiche.md), classe [cMapi32](../classes/cMapi32/fiche.md) (envoi en Simple MAPI), procédures [procedures_globales_de_eddas2](../procedures/procedures_globales_de_eddas2/fiche.md) (`SPC`, `SUPPRIME_CARACTERE_INTERDIT`, `ExtraitNomPdf`)
- Dépend de : feature-parametrage-edi, feature-honoraires, feature-etablissements, feature-beneficiaires, feature-referentiels (CODEVOIE, INSEE, DEPAR), feature-suivi-declarations
- Candidats à écarter : duplication de la fenêtre à chaque millésime (millésime tiré du nom de la fenêtre) ; envoi par le client de messagerie du poste (trois méthodes : Simple MAPI, OLE Outlook, MS Exchange)
- Absents : `GestionLicence::AjoutFichierINFENT` (envoi API), `WS_Licences.verifieDepotEDIPARTSIRETS` (dépôts déjà faits)
- Décision : ancienne feature-envoi-edi fusionnée ici le 2026-11-25 (validation du découpage) — ses objets étaient déjà ceux de la génération

## feature-retours-edi-api : Suivi des dépôts et retours DGFiP par API

En télédéclaration par API, l'utilisateur suit ses dépôts tels que les connaît le service de l'éditeur : numéro ADS, dossier, date, état (envoyé, reçu, accepté, en anomalie, refusé), filtrés par année et par dossier. Pour un dépôt, il consulte le compte rendu ou l'accusé de réception, la liste des erreurs, et les imprime.

- Objets : fenêtre [EDI_SUIVI_DAS_API1](../fenetres/EDI_SUIVI_DAS_API1/fiche.md), fenêtre [EDI_PART_REPONSE](../fenetres/EDI_PART_REPONSE/fiche.md), fenêtre [FEN_Erreur](../fenetres/FEN_Erreur/fiche.md)
- Dépend de : feature-generation-edi, feature-dossiers
- Reprend de feature-dossiers : bouton de suivi des dépôts par API dans la liste des dossiers (DOSSIER_FEN) ; choix, par MENUGEN, de cette fenêtre ou d'EDI_SUIVI_DAS selon la licence et `EDI_PARAM.PAR_EDI_API`
- Absents : service web WS_Licences (`RecupReponseDepotInitialEDIPART5`, `RecupPieceDepot2`, `RecupARParNumeroADS`), état CR_ARs_EDI_API

## feature-echange-dossiers : Échange de dossiers entre installations

L'utilisateur exporte un ou plusieurs dossiers complets (suivi, établissements, salariés, honoraires et bénéficiaires) dans un fichier d'échange `EXPORT.DS2`, et l'importe sur une autre installation : les dossiers existants sont remplacés ou renumérotés, bénéficiaires et professions sont fusionnés.

- Objets : fenêtre [EXPORT](../fenetres/EXPORT/fiche.md), fenêtre [IMPORT](../fenetres/IMPORT/fiche.md), table [SALARIE](../schemas/SALARIE/fiche.md), table [SAL_ACTION](../schemas/SAL_ACTION/fiche.md)
- Dépend de : feature-dossiers, feature-etablissements, feature-beneficiaires, feature-honoraires, feature-suivi-declarations
- Reprend de feature-dossiers : suppression en cascade des salariés et de l'actionnariat avec le dossier
- Candidats à écarter : transport des salariés et de l'actionnariat salarié (ancienne déclaration des salaires, rien ne les saisit ni ne les déclare) ; la réorganisation enchaînée après l'import (hors périmètre)
- Absents : données de SALARIE et SAL_ACTION (`donnees.xlsx` à réexporter)

## Hors périmètre

- fenêtre [GSAUVE](../fenetres/GSAUVE/fiche.md) — sauvegarde de toute la base locale en archive compressée `.wdz` sur un disque ou une clé, proposée aussi à la fermeture de MENUGEN : sans objet quand les données sont hébergées
- fenêtre [GRESTOR](../fenetres/GRESTOR/fiche.md) — restauration de cette archive par-dessus les fichiers de données locaux (et la fenêtre ALERTE_RESTORE, non exportée)
- fenêtre [REORG](../fenetres/REORG/fiche.md) — réindexation et compactage des fichiers HFSQL, lancée par le menu, la ligne de commande `TRI`, et après restauration, import et purge
- fenêtre [imgint](../fenetres/imgint/fiche.md) — réservoir d'images de l'exécutable (euro, logo DGI) ; non atteinte, ses images sont imprimées par leur nom (`EURO.bmp` dans EDIARCH) : un fichier statique en web
- fenêtre [IMAGE_DAS_PDF](../fenetres/IMAGE_DAS_PDF/fiche.md) — réservoir des fonds de formulaires DAS2 2012 à 2020 ; non atteinte, ses images ne sont imprimées que par EDIVIERGE et Déclaration_2021_des_honoraires_sur_papier (code mort) et, **[déduit]**, par les éditions d'archives non exportées
- procédures [procedures_globales_de_eddas2](../procedures/procedures_globales_de_eddas2/fiche.md), procédure `XTB` — surcouche d'accès HFSQL avec réessai sur enregistrement bloqué ; procédure `CONTROLE_VERSION` — contrôle de version du client par FTP, sans appelant (ni MENUGEN ni le code du projet)
- parties de [MENUGEN](../fenetres/MENUGEN/fiche.md) et de [code_projet](../procedures/code_projet/fiche.md) — contrôle de la résolution d'écran, « Rétablir le fenêtrage initial » (base de registre), mise à jour automatique du logiciel, création des fichiers de données absents, copie de l'aide `.chm`, réglages HFSQL ; classe GestionProxy (non exportée, jamais utilisée)

## Code mort

- fenêtre [EDI_PART_LISTE_RETOUR](../fenetres/EDI_PART_LISTE_RETOUR/fiche.md) — non atteinte : son seul appel (EDI_SUIVI_DAS_API1, `code-brut.md` l. 78) est en commentaire **[certain]**
- fenêtre [FEN_Nouveaute](../fenetres/FEN_Nouveaute/fiche.md) — non atteinte : son seul appel (MENUGEN, `code-brut.md` l. 80) est en commentaire **[certain]**
- fenêtre [Lecteur_PDF](../fenetres/Lecteur_PDF/fiche.md) — atteinte dans le texte (`Ouvre(Lecteur_PDF, MonPDF)` d'EDI_PART_REPONSE) mais jamais ouverte : le bouton qui l'ouvre est dans une zone répétée que rien ne remplit, la boucle de remplissage étant en commentaire (EDI_PART_REPONSE A-01) **[certain]**
- fenêtre [EDIVIERGE](../fenetres/EDIVIERGE/fiche.md) — non atteinte : aucune source n'y fait référence, aucune option de menu de MENUGEN ne parle de liasse vierge, les noms construits de MENUGEN ne visent que `EDIPAP_`, `edipap_`, `GTDBILAT_` et `EDIDAS_` **[déduit]** : une édition d'archive non exportée pourrait l'ouvrir, mais edipap_2025, sa copie la plus récente, ne le fait pas
- fenêtre [Déclaration_2021_des_honoraires_sur_papier](../fenetres/Déclaration_2021_des_honoraires_sur_papier/fiche.md) — non atteinte : aucune source ne l'ouvre ; l'option de menu au nom voisin `Déclaration_2021_des_honoraires_sur_papier_imprimé_DAS2` ouvre `edipap_2021` (MENUGEN, export l. 2106) **[déduit]**
- fenêtre [recup_INSEE](../fenetres/recup_INSEE/fiche.md) — non atteinte : aucune source ni option de menu ne la nomme (le `Ouvre(FICH…)` est un `xlsOuvre`) ; outil de développeur **[déduit]**
- fenêtre [recup_Pays_INSEE](../fenetres/recup_Pays_INSEE/fiche.md) — non atteinte : aucune source ni option de menu ne la nomme (le `Ouvre(NOMFIC…)` est un `fOuvre`) ; outil de développeur **[déduit]**
- table [SRVFISC](../schemas/SRVFISC/fiche.md) — non atteinte : ni lue, ni écrite, ni réindexée ; son nom et ses rubriques propres n'apparaissent dans aucune autre source **[certain]**
