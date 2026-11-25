# État du reverse eddas2

Mis à jour le 2026-11-25 · Phase : rédaction

## Analyse — 69/69

### Schémas — 17/17
- ❓ BENEF — 3 questions
  - Décision : colonne d'icône « cadenas » (chemin local `C:\Users\netcompil.PCSOFT\...`) de `table.xlsx` ignorée — artefact de l'export, sans sens pour la structure (même cas dans HONOR à partir d'AVCOD2)
  - Décision : fiche corrigée le 2026-11-24 (A-01, §1, §2, §3, §5, dépendance EDIARCH) — elle disait que RECUP écrit `BENEF.PROFESSION` (il n'écrit que `CODPROF`), relevé par RECUP ; la conséquence de A-01 contient encore une décision (« la nouvelle version ne garde que CODPROF »), laissée à frame-lot
- ❓ CABINET — 1 question
- ❓ CODEMP — 2 questions
- ❓ CODEVOIE — 2 questions
  - Décision : `sources/donnees.xlsx` est un dossier vide (propriétaire root), pas un classeur — laissé en place et ignoré, analyse depuis `table.xlsx` seul ; export des données à refaire
- ❓ DEPAR — 2 questions
- ❓ DOSSIER — 3 questions
  - Décision : fiche corrigée le 2026-11-24 (§1, §2, §3, §4, §6, §7, A-02, A-07, Q2), puis (§2, §5, A-02, A-05, A-14, Q2 résolue, Q3) — recherche par DSCLEUNIK dans EDI_SUIVI_DAS, EDIARCH = édition de contrôle, codes PROCDEC certains, établissement émetteur précisé ; relevé par EDI_SUIVI_DAS, EDIARCH, edipap_2025
- ❓ EDI_PARAM — 1 question
  - Décision : fiche corrigée le 2026-11-24 (§1, §2, §7, §8, A-04, A-05) — elle attribuait à cDasEDIApi un UNB et un NAD+PO que le code n'émet pas (`//:SegmentUNB()` en commentaire, `Segment1_NAD_PO` jamais appelée), relevé par cDasEDIApi
- ❓ EDISUIVI — 2 questions
- ❓ ETABL — 2 questions
- ❓ HONOR — 2 questions
  - Décision : fiche corrigée le 2026-11-24 (A-01, A-02, A-05, A-06, A-07, §2, §4, §7) — elle prêtait au TD-bilatéral un cumul par bénéficiaire que le code ne fait pas (recherche en commentaire dans GTDBILAT_2025 l. 1253-1266), relevé par GTDBILAT_2025
  - Remarque : Q3 (libellés des cases AVCOD/IRCOD/TXCOD) résolue par HONOR1 (capture de l'export p. 2 : Nourriture, Logement, Voiture, Autre, NTIC / Allocations forfaitaires, Remboursements, Directe par l'employeur / taux réduit, dispense de taux) ; la combo DEVISE de HONOR1 ne propose que « EUR »
  - Décision : fiche corrigée une 2e fois le 2026-11-24 (§2, §4, A-07, Q3 résolue) — libellés des modalités, DEVISE « EUR » seule (FRF ne peut plus venir que d'anciennes données ou d'IMPORT), pointage DEJADEC/DECSAL (HONOR_FEN A-09, A-11, A-17 ; HONOR1 A-06), relevé par HONOR1 et HONOR_FEN
  - Décision : fiche corrigée une 3e fois le 2026-11-24 (dépendance EDIDAS_2025) — elle lui prêtait un cumul par bénéficiaire ; EDIDAS_2025 ne cumule rien (`CUMBENEF`, TABLE2 : code mort), relevé par EDIDAS_2025
- ❓ INSEE — 4 questions
- ✅ Millesime_OrdreEDI
  - Décision : fiche corrigée le 2026-11-24 (§1, §7 R-00 et R-03, séquence, §8, A-01, A-05) — la ligne du millésime est créée à chaque lancement par le code du projet, la branche « ligne absente » n’est pas atteinte en marche normale, relevé par code_projet
- ✅ PAYS
- ❓ PROFES — 4 questions
- ❓ SAL_ACTION — 3 questions
  - Décision : `sources/donnees.xlsx` est un dossier vide (propriétaire root), pas un classeur — laissé en place et ignoré, analyse depuis `table.xlsx` seul ; export des données à refaire
- ❓ SALARIE — 3 questions
  - Décision : `sources/donnees.xlsx` est un dossier vide (propriétaire root), pas un classeur — laissé en place et ignoré, analyse depuis `table.xlsx` seul ; export des données à refaire
- ❓ SRVFISC — 2 questions

### Procédures — 3/3
- ❓ procedures_2025 — 1 question
  - Décision : vrai code déposé le 2026-11-24 (procédures d'impression papier DAS2_T, DAS2_I, DAS2_I_V, DAS_LIGNE) ; l'ancien doublon de cMapi32 est écarté dans `sources/doublon-cMapi32-ecarte.md`
  - Décision : écarté, seul l'original est analysé — `code-brut.md` identique octet pour octet à celui de classes/cMapi32, et il contient la classe `cMapi32` : c'est un mauvais copier-coller, le vrai code de la collection est à réexporter
- ✅ code_projet
  - Décision : code du projet (initialisation, déclarations globales `T*`/`G*`) déposé le 2026-11-24 dans `procedures/`, analysé comme une collection de procédures — c'est le code exécuté avant MENUGEN
- ❓ procedures_globales_de_eddas2 — 3 questions
  - Décision : fiche corrigée le 2026-11-24 (§1, §2 XTB, CONTROLE_VERSION, ObtenirNomFichierTdBilateral, §3, A-04, A-10, A-11, Q2) — globales déclarées par le code du projet, `creation` appelée 12 fois par lui, CONTROLE_VERSION sans appelant (code mort probable), relevé par code_projet
  - Décision : fiche corrigée le 2026-11-24 (tableau XTB, RG-XTB-2, A-04, utilisateurs, Q1) — `"precedent"` dit jamais employé alors que BENEF_FEN s'en sert (code dans son export PDF), relevé par BENEF_FEN

### Classes — 3/3
- ❓ cDASEDI — 5 questions
- ❓ cDasEDIApi — 6 questions
- ❓ cMapi32 — 1 question

### Fenêtres — 45/45
- ❓ BENEF1 — 6 questions
- ✅ BENEF2
  - Remarque : fiche refaite le 2026-11-24 avec « Tous les codes »
- ❓ BENEF_FEN — 4 questions
  - Remarque : fiche de test antérieure au reverse, à refaire au modèle avec les fiches des tables
  - Remarque : `code-brut.md` partiel (déclarations globales seules), le code des champs est dans le PDF
- ❓ Déclaration_2021_des_honoraires_sur_papier — 3 questions
- ❓ DOSSIER1 — 2 questions
  - Décision : dossier `DOSSIER_1` renommé `DOSSIER1` — l'export PDF et les appels (`Ouvre(DOSSIER1…)`) nomment la fenêtre `DOSSIER1`
  - Remarque : bloqué le 2026-11-24 — fiche et code.md écrits (RG-01 à RG-14, A-01 à A-13, 4 questions), mais le code d'ouverture (suite des déclarations globales : chargement en modification, DATCLOT, DEPENT, focus) manque dans le PDF comme dans `code-brut.md` ; au réexport « Tous les codes », compléter §4 « Ouverture », les déclarations globales de code.md, Q1, Q2 et A-08
  - Remarque : « Tous les codes » reçu le 2026-11-24 (478 lignes, débute par `procédure DOSSIER1(Gmod,Gcreat)`), débloque l'analyse
- ❓ DOSSIER_FEN — 3 questions
  - Remarque : fiche refaite le 2026-11-24 avec « Tous les codes »
- ❓ EDIARCH — 3 questions
- ❓ EDIDAS_2025 — 4 questions
  - Remarque : A-01 renvoie encore à une correction de la fiche HONOR (§7), faite depuis — phrase à retirer à la prochaine passe
- ❓ edipap_2025 — 1 question
  - Décision : fiche corrigée le 2026-11-24 (§2, §4, §7, A-04, A-13, A-16 ajoutée, Q1 et Q3 résolues) — DAS2_*_2025 tracent la grille vierge (procedures_2025), seuil = 2400, décalage de 1 mm du 2e bénéficiaire sur DAS2-I recto, relevé par procedures_2025 et code_projet
- ❓ EDI_PART_LISTE_RETOUR — 2 questions
  - Remarque : `code-brut.md` ne contient que des lignes vides, analyse depuis le PDF seul
- ❓ EDI_PART_REPONSE — 3 questions
  - Remarque : `code-brut.md` vide, analyse depuis le PDF seul
  - Décision : `code-brut.md` modifié le 2026-11-24 mais réduit à 3 lignes de commentaire (`// Version 1`, `// Description`, `// Affichage de texte Markdown`), sans code — fiche gardée, pas de nouvelle analyse
- ❓ EDI_PRESTATAIRE — 1 question
- ❓ EDI_SUIVI_DAS — 1 question
  - Décision : fiche corrigée le 2026-11-24 (§2, §4, §6, §7, A-11, Q2 résolue) — `TANNEE` entier (code du projet), SELDOS écrite par DOSSIER_FEN, relevé par code_projet et DOSSIER_FEN
- ❓ EDI_SUIVI_DAS_API1 — 5 questions
- ❓ EDIVIERGE — 3 questions
- ❓ ETABL1 — 2 questions
- ❓ ETABL_FEN — 2 questions
- ❓ EXPORT — 2 questions
  - Décision : fiche corrigée le 2026-11-24 (A-06, A-10, §10) — `INILit` sans chemin lit dans le répertoire de Windows, pas le répertoire courant ; profession retrouvée par libellé à l'import, relevé par IMPORT
- ❓ FEN_Erreur — 2 questions
- ✅ FEN_Nouveaute
  - Remarque : PDF seul, pas de `code-brut.md`
- ❓ GAPROPOS — 2 questions
- ❓ GRESTOR — 2 questions
- ❓ GSAUVE — 2 questions
  - Décision : `code_brut.md` écarté en `sources/code-brut-ecarte-copie-de-GRESTOR.md` — identique octet pour octet à celui de GRESTOR et c'est du code de restauration (`ALERTE_RESTORE`, décompression), absent du PDF de GSAUVE ; analyse depuis le PDF seul, « Tous les codes » de GSAUVE à réexporter
  - Décision : le 2026-11-24, l'utilisateur a collé le vrai code de GSAUVE (sauvegarde `zipCrée`, `REPSAUV`) dans le fichier écarté ; renommé `sources/code-brut.md`, sources modifiées après la fiche, à refaire
- ❓ GTDBILAT_2025 — 4 questions
- ❓ HONOR1 — 3 questions
- ✅ HONOR2
- ❓ HONOR3 — 1 question
- ❓ HONOR_FEN — 3 questions
  - Décision : fiche corrigée le 2026-11-24 (§2, §4, T-08, A-12 retirée, Q1 résolue) — `TANNEE` est un entier (code du projet), `TANNEE+1` donne 2026, relevé par code_projet
- ❓ IDENTSIG — 2 questions
- ✅ IMAGE_DAS_PDF
- ✅ imgint
- ❓ IMPORT — 3 questions
  - Décision : fiche corrigée le 2026-11-24 (RG-09, A-04, libellé de profession) — le ` N` écrit par EXPORT pour un code orphelin devient `N` après `SansEspace` (code-brut l. 406-411), relevé par la correction d'EXPORT
- ✅ Lecteur_PDF
- ❓ MENUGEN — 4 questions
  - Décision : fiche corrigée le 2026-11-24 (§2 globales, §4 ouverture et menu 362, T-02, §7, A-04, Q1 et Q5 résolues) — valeurs des globales posées par le code du projet, `TNDOS=0` à chaque ouverture de DOSSIER_FEN, relevé par code_projet et DOSSIER_FEN
- ❓ PROFES1 — 2 questions
- ✅ PROFES_FEN
- ❓ PROFES_RECLAS — 1 question
- ✅ PURGE_HONORAIRES
- ❓ RECAPHON — 1 question
  - Remarque : sources modifiées après la fiche, à refaire — « Tous les codes » reçu le 2026-11-24
- ❓ RECUP — 2 questions
- ❓ recup_INSEE — 1 question
- ❓ recup_Pays_INSEE — 2 questions
- ❓ REORG — 2 questions
- ❓ SELCP — 2 questions
- ❓ SELCP1 — 2 questions

### États — 1/1
- ❓ E_SUIVI_DAS — 3 questions

## À exporter depuis WinDev

Objets cités par une fiche mais absents de `docs/reverse/`, ou sources à réexporter.
- ✅ procédures procedures_2025 — reçu le 2026-11-24 — le `code-brut.md` déposé est celui de la classe cMapi32 ; contient sans doute les procédures d'impression des imprimés `DAS2_T_<année>`, `DAS2_I_<année>`, `DAS2_I_V_<année>` (2018 à 2020 et suivantes) et `S2460_LIGNE_2018`, appelées par EDIVIERGE, edipap_2025, Déclaration_2021_des_honoraires_sur_papier et introuvables ailleurs — le code réexporté ne porte que le millésime 2025
- ⬜ procédures DAS2_T, DAS2_I, DAS2_I_V et DAS_LIGNE des millésimes 2018 à 2020 (collections `procedures_2018` à `procedures_2020` **[déduit]**) — appelées sans paramètre par EDIVIERGE (edi5/6/7), les 2020 aussi par Déclaration_2021_des_honoraires_sur_papier ; relevées par procedures_2025
- ✅ fenêtre GSAUVE (« Tous les codes ») — reçu le 2026-11-24 — le `code_brut.md` déposé est celui de GRESTOR
- ✅ fenêtre DOSSIER_FEN (« Tous les codes ») — reçu le 2026-11-24 — `code-brut.md` vide ou incomplet : le code de `VOIRRETOUREDI` n'est que dans le PDF (l. 1680-1690)
- ⬜ fenêtre EDI_PART_LISTE_RETOUR (« Tous les codes ») — `code-brut.md` vide
- ➖ fenêtre EDI_PART_REPONSE (« Tous les codes ») — `code-brut.md` vide — sans code au-delà du PDF, confirmé par l'utilisateur le 2026-11-24
- ✅ fenêtre RECAPHON (« Tous les codes ») — reçu le 2026-11-24 — `code-brut.md` vide
- ⬜ fenêtre FEN_Nouveaute (« Tous les codes ») — pas de `code-brut.md`
- ✅ fenêtre BENEF2 (« Tous les codes ») — reçu le 2026-11-24 — `code-brut.md` vide
- ⬜ table CODEVOIE (données) — `sources/donnees.xlsx` est un dossier vide (propriétaire root) : le supprimer (`sudo rmdir`) puis réexporter les données
- ⬜ table CODEMP (données) — pas de `donnees.xlsx` ; aucune fenêtre exportée ne lit ni n'écrit la table (seul REORG la réindexe) : une saisie des emplois existe-t-elle hors export ?
- ⬜ table DEPAR (données) — pas de `donnees.xlsx` : contenu réel inconnu (20 ou 2A/2B, 97, 98, 99)
- ➖ fenêtre MOTPAS — appelée par DOSSIER_FEN, EXPORT, BENEF2 (`Ouvre(MOTPAS,<booléen>)`, retour booléen) ; relevée par DOSSIER — non exportée : sans objet dans la nouvelle application, décision de l'utilisateur le 2026-11-24 ; ses appels restent décrits dans les fiches
- ⬜ table SALARIE (données) — `sources/donnees.xlsx` est un dossier vide (propriétaire root) : le supprimer (`sudo rmdir`) puis réexporter les données
- ⬜ table SAL_ACTION (données) — `sources/donnees.xlsx` est un dossier vide (propriétaire root) : le supprimer (`sudo rmdir`) puis réexporter les données
- ✅ fenêtre DOSSIER1 (« Tous les codes ») — reçu le 2026-11-24 — `code-brut.md` réduit à 2 lignes, le code est dans le PDF ; **bloquant** : le code d'ouverture (suite des déclarations globales) n'est nulle part
- ⬜ table SRVFISC (données) — `sources/donnees.xlsx` absent : dirait si le référentiel est alimenté en production (aucun code ne lit ni n'écrit la table)
- ⬜ table Millesime_OrdreEDI (données) — `sources/donnees.xlsx` absent : vérifierait la séquence réelle des ordres (A-01, A-02)
- ✅ code du projet (initialisation, déclarations globales) — reçu le 2026-11-24 dans procedures/code_projet — déclare `TVERSION`, `TANNEE`, `TNUMENR`, `TDECL_EN`, `TVERSDEMO`, `gMontantMaxDeclaHonoraires`, `gsNomLogiciel`, `gsVersionLogiciel`, `GFichier_aide` et appellerait `CONTROLE_VERSION` (sans appelant exporté ; MENUGEN n'initialise aucune de ces globales) ; relevé par procedures_globales_de_eddas2, MENUGEN
- ⬜ état CR_ARs_EDI_API — appelé par EDI_PART_REPONSE (`iImprimeEtat(CR_ARs_EDI_API, DateSys(), Mail_reponse)`)
- ⬜ service web WS_Licences (description importée dans le projet : méthodes et formats de réponse) — appelé par EDI_PART_REPONSE (`RecupARParNumeroADS`), EDI_PART_LISTE_RETOUR (`RecupPieceDepot2`), FEN_Erreur, EDI_SUIVI_DAS_API1, EDIDAS_2025 (`verifieDepotEDIPARTSIRETS`)
- ⬜ classe GestionLicence (`GestionLicence(…)`, `VerificationAutoMaj`, `possedeEDIAPI`, `AjoutFichierINFENT` : valeurs de retour) — appelée par MENUGEN, EDIDAS_2025
- ⬜ classe GestionProxy — instanciée par MENUGEN, jamais utilisée
- ⬜ fenêtres edipap_2015 à edipap_2024 — ouvertes par MENUGEN (sous-menu Déclarations archives, options fixes, atteignables dès qu'un dossier est courant) ; `Ouvre(edipap_2018)` perdu dans l'export PDF, présent dans `code-brut.md`
- ⬜ fenêtres GTDBILAT_2020 à GTDBILAT_2024 — ouvertes par MENUGEN (menu Déclarations par internet, options fixes, refusées en version d'évaluation)
- ⬜ fenêtre ALERTE_RESTORE — appelée par GRESTOR (`Ouvre`, fin d'initialisation, retour non lu)
- ⬜ fenêtre EDI_SUIVI_DAS (« Tous les codes ») — `code-brut.md` incomplet (déclarations globales, fin d'initialisation et fermeture seules), code des champs pris dans le PDF
- ⬜ état E_SUIVI_DAS (documentation technique PDF) — seul `code-brut.md` déposé : source de données, blocs et rubriques imprimées inconnus
- ⬜ état EDI_RESUME_HONORAIRES_2020 — appelé par GTDBILAT_2025 (`iImprimeEtat(…, "2025")`, rapport d'envoi)

## Cartographie

- ✅ Cartographie faite
- ✅ Découpage validé par l'utilisateur

## Rédaction — 13/13

- ❓ feature-referentiels — 10 à trancher → transmis à frame-lot le 2026-11-25
- ❓ feature-beneficiaires — 9 à trancher → transmis à frame-lot le 2026-11-25
- ❓ feature-dossiers — 11 à trancher → transmis à frame-lot le 2026-11-25
- ❓ feature-etablissements — 7 à trancher → transmis à frame-lot le 2026-11-25
- ❓ feature-honoraires — 10 à trancher
- ❓ feature-traitements-honoraires — 11 à trancher
- ❓ feature-suivi-declarations — 6 à trancher
- ❓ feature-editions — 8 à trancher
- ❓ feature-declaration-tdbilateral — 8 à trancher
- ❓ feature-parametrage-edi — 6 à trancher
- ❓ feature-generation-edi — 13 à trancher
- ❓ feature-retours-edi-api — 12 à trancher
- ❓ feature-echange-dossiers — 8 à trancher

## Cadrage

- ✅ Cadré le 2026-11-25 — 13/13 lots, voir `cadrage.md`
