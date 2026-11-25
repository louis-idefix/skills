# BENEF_FEN : Bénéficiaires d'honoraires

> Fiche de reverse engineering de la fenêtre WinDev `BENEF_FEN` (projet `eddas2`).
> Code par événement : [code.md](code.md). Sources brutes : [sources/](sources/).
>
> Repères de fiabilité : **[certain]** = lu dans le code ou l'export. **[déduit]** = interprété, à confirmer.

## 1. Rôle

Liste de gestion des **bénéficiaires d'honoraires** (table [BENEF](../../schemas/BENEF/fiche.md), commune à tous les dossiers) : l'utilisateur la parcourt triée par nom, la restreint à une profession, s'y positionne par nom, code postal ou bureau distributeur, et de là ajoute, modifie (fenêtre [BENEF1](../BENEF1/fiche.md)) ou supprime un bénéficiaire. La suppression est refusée tant que le bénéficiaire a des lignes d'honoraires ; l'utilisateur peut alors ouvrir [BENEF2](../BENEF2/fiche.md), qui liste ces lignes et permet de tout supprimer.

Deux modes, choisis par l'appelant (`Gcas`) :

- **gestion** (`Gcas` = 1, depuis le menu principal) : Ajouter, Modifier, Supprimer ; pas de bouton Sélection ;
- **sélection** (`Gcas` = 2, depuis la saisie d'une ligne d'honoraires) : bouton Sélection et double-clic pour choisir un bénéficiaire et le renvoyer à l'appelant ; Supprimer caché ; Ajouter et Modifier restent disponibles.

Titre de la fenêtre : « Bénéficiaires d'honoraires » (libellé dans l'éditeur : « Mise à jour d'un benéficiaire »).

## 2. Appel et paramètres

    Ouvre(BENEF_FEN, Gcas, Gok)

Déclaration : `procédure BENEF(Gcas,Gok)` : la procédure s'appelle **BENEF**, pas BENEF_FEN. Fenêtre libre, centrée à l'écran, 801 × 538, redimensionnable, sans contexte HFSQL indépendant (les buffers de fichiers sont partagés avec l'appelant).

| Paramètre | Sens | Rôle |
|---|---|---|
| Gcas | entrée | 2 = mode sélection ; toute autre valeur = mode gestion (les appelants passent 1) |
| Gok | sortie (par référence) | Vrai si l'utilisateur a choisi un bénéficiaire par Sélection (ou double-clic en mode sélection) ; Faux s'il a quitté par le bouton Quitter. Non modifié si la fenêtre est fermée par la croix ou par `XTB` (refus du réessai sur blocage). Le bénéficiaire choisi est l'enregistrement BENEF **laissé en mémoire** (buffer `BE`), celui de la ligne courante **[déduit]** |

Appelants :

- [MENUGEN](../MENUGEN/fiche.md), menu « Fichiers › Bénéficiaires d'honoraires » et bouton d'icône `IBENEF` : `Ouvre(BENEF_FEN,1,Faux)` (mode gestion, retour ignoré : la constante `Faux` est passée à la place d'une variable) ;
- [HONOR1](../HONOR1/fiche.md), bouton `RECHBENEF` : `Gok est un booléen` puis `Ouvre(BENEF_FEN,2,Gok)` ; si `Gok`, HONOR1 recopie `BE.BECLEUNIK`, `BE.RAIS` + `BE.PRENOM`, `BE.ADR4A`, `BE.ADR4B`, relit la profession par `BE.CODPROF` et colore le montant selon `BE.TYPHON`.

Variables globales de la fenêtre (bloc `global` des déclarations) : `CleParcours` (clé de parcours courante : `"RAIS"`, `"ADR4A"` ou `"ADR4B"`), `Valrech` (valeur de positionnement), `Gcrebe` (retour de BENEF1), `Gbecle` (identifiant passé à BENEF2, que BENEF2 déclare `externe`). Globale du projet lue : `GFichier_aide` (fichier d'aide).

## 3. Écran

### Recherche rapide (cadre « Champs de recherche rapide », libellé `LIBCOMMENT`)

| Champ | Libellé à l'écran | Rubrique | Type / taille | Remarques |
|---|---|---|---|---|
| RAISRECH | (aucun, 1er champ du cadre) | non lié | saisie texte, 50 | Masque « TOUT EN MAJUSCULES (lettres, chiffres…) ». Recherche par nom (clé `RAIS`). Ordre de navigation 1 |
| PROFES | (aucun) | non lié | combo mémoire, non triée | Filtre profession. Ligne 1 = « Tous » (complété à 50 caractères, code `0`), puis une ligne par profession de [PROFES](../../schemas/PROFES/fiche.md), dans l'ordre de la clé `PROFESSION` (libellé croissant) : `PR.PROFESSION` + tabulation + `PR.CODPROF`. La valeur du champ est l'**indice** de la ligne (1 = Tous) ; le code est relu dans la 2ᵉ colonne de la ligne (`ExtraitChaîne(…,2)`) |
| CPRECH | (aucun) | non lié | saisie texte, 5 | Sans masque. Recherche par code postal (`ADR4A`) |
| BDISRECH | (aucun) | non lié | saisie texte, 26 | Masque « TOUT EN MAJUSCULES ». Recherche par bureau distributeur (clé `ADR4B`) |

Les trois champs de saisie ont l'effacement automatique (le contenu est sélectionné à l'entrée **[déduit]**).

### Liste (`Table_BENEF`, libellé « Table Bénéficiaire »)

Table fichier sur BENEF, en affichage seul, à **parcours programmé** (lecture premier / précédent / suivant / dernier par code, selon `CleParcours`), « Utiliser HFiltre » coché, mode « compatible 5.5 ». Mode loupe « Filtre <contient> » sur les colonnes. Double-clic : bouton MODIFIER (propriété de l'éditeur), remplacé par SELECTION en mode sélection. L'export indique « Mode de sélection : Sans sélection » (question 3).

| Colonne | Titre | Rubrique | Taille | Remarques |
|---|---|---|---|---|
| TYPPER | T | BENEF.TYPPER | — | Colonne liste : une seule valeur ajoutée à l'ouverture, l'image `homme-.bmp` (« personne physique »), affichée pour `TYPPER` = 1 ; rien pour une personne morale (`TYPPER` = 2) **[déduit]** |
| RAIS | Nom ou Raison sociale | BENEF.RAIS | 80 | |
| PRENOM | Prénom | BENEF.PRENOM | 40 | |
| PROFESSION | Profession | BENEF.PROFESSION | 30 | libellé recopié dans BENEF (pas relu dans PROFES) |
| ADR4A | CP | BENEF.ADR4A | 5 | |
| ADR4B | Bureau distributeur | BENEF.ADR4B | 32 | |
| BECLEUNIK | Identifiant de BENEF | BENEF.BECLEUNIK | — | masque `+9 999 999 999` |
| SIRET | Siret | BENEF.SIRET | 14 | |
| CODCOM | Code INSEE | BENEF.CODCOM | 5 | |
| NOMCOM | Commune ou ville étrangère | BENEF.NOMCOM | 32 | |

Ordre par défaut : nom (`RAIS`) croissant.

**Boutons** (colonne de droite) :

| Bouton | Libellé | État initial | Type | Action |
|---|---|---|---|---|
| SELECTION | Sélection | actif, caché en mode gestion | normal | Renvoie le bénéficiaire courant et ferme |
| NOUVEAU | Ajouter | actif | normal | Ouvre BENEF1 en création |
| MODIFIER | Modifier | grisé | **validation** (touche Entrée) | Ouvre BENEF1 en modification ; aussi double-clic en mode gestion |
| SUPPRIME | Supprimer | grisé, caché en mode sélection | normal | Supprime le bénéficiaire courant après contrôle |
| FERMER | Quitter | actif | abandon (touche Échap) | Ferme sans sélection |
| AIDE | (icône) | actif | interruption | Aide en ligne |

## 4. Comportements

### Ouverture

1. La fenêtre est rendue visible (`// Pour compatibilité 5.5`).
2. Remplissage de la combo profession : « Tous » (code 0), puis toutes les professions par libellé croissant ; « Tous » est sélectionné.
3. Ajout de l'image « personne physique » à la colonne T.
4. Mode sélection (`Gcas` = 2) : Sélection actif et visible, double-clic sur la liste = Sélection, Supprimer caché. Sinon : Sélection caché.
5. Clé de parcours = nom (`RAIS`), le curseur est placé sur la liste.
6. Remplissage de la liste (voir « Remplissage de la liste »), puis : liste vide → Modifier grisé (et Supprimer grisé en mode gestion) ; sinon → Modifier actif (et Supprimer actif en mode gestion).

### Remplissage de la liste

Exécuté à l'initialisation et à chaque réaffichage depuis le début (`TableAffiche(…,taDébut)`) ; les lignes suivantes, précédentes ou la dernière sont lues dans l'ordre de la clé `CleParcours`.

1. Tout filtre sur BENEF est désactivé.
2. **Profession = « Tous »** : positionnement par `XTB("BENEF",CleParcours,Valrech,"recherche")`, recherche **générique** sur la clé (premier enregistrement dont la clé commence par `Valrech` **[déduit]**, convention `XTB`). La liste affiche à partir de cet enregistrement, puis les suivants dans l'ordre de la clé **jusqu'à la fin du fichier** : c'est un positionnement, pas un filtre **[déduit]**. `Valrech` vide → depuis le premier. Recherche sans résultat : question 2.
3. **Une profession choisie** (code *c*) : un filtre HFSQL est posé sur BENEF, sur la clé `CleParcours`, bornes `Caract(0)` à `Caract(255)`, avec la condition :
   - par défaut : `CODPROF=c` ;
   - clé nom et `RAISRECH` non vide : `rais]='<RAISRECH>' et CODPROF=c` ;
   - clé code postal et `CPRECH` non vide : `adr4a='<CPRECH>' et CODPROF=c` (égalité) ;
   - clé bureau distributeur et `BDISRECH` non vide : `adr4b]='<BDISRECH>' et CODPROF=c`.
   
   Les apostrophes de la saisie sont échappées (`'` → `\'`). L'opérateur `]=` est **[déduit]** « commence par » (question 1). La saisie est lue dans le champ lui-même, pas dans `Valrech`. Si la pose du filtre échoue (`HFiltre` renvoie une chaîne vide) : bip, message RG-01, la combo revient sur « Tous » (sans réafficher). Puis lecture du premier enregistrement (`XTB … "premier"`, qui ignore `Valrech`).

### Recherche par nom, code postal ou bureau distributeur (RAISRECH, CPRECH, BDISRECH)

1. **Entrée** dans le champ : si la clé de parcours n'est pas déjà celle du champ (`RAIS`, `ADR4A`, `ADR4B`), elle le devient, `Valrech` est vidé et la liste est réaffichée depuis le début.
2. **À chaque frappe** : `Valrech` = contenu du champ, la liste est réaffichée depuis le début (positionnement sur la saisie, ou filtre si une profession est choisie).
3. **Sortie** du champ : le champ est vidé, sans réaffichage ; la liste reste positionnée sur la dernière saisie (`Valrech` n'est pas vidé) (A-05).

La recherche par code postal porte sur `ADR4A`, qui n'est **pas une clé** de BENEF (A-02).

### Choix d'une profession (PROFES)

La liste est réaffichée depuis le début, avec la clé de parcours courante.

### Ajouter (NOUVEAU)

1. `Gcrebe` = Faux, ouverture modale de BENEF1 en création (`Ouvre(BENEF1,1,Gcrebe)`).
2. Si BENEF1 a enregistré (`Gcrebe` = Vrai) : clé de parcours = nom, `Valrech` = nom du nouveau bénéficiaire (`BE.RAIS`, buffer laissé par BENEF1), réaffichage depuis le début : la liste se positionne sur ce nom (sauf profession choisie, où le filtre ignore `Valrech`). Le champ RAISRECH n'est pas rempli.
3. Dans tous les cas, états des boutons recalculés : liste non vide → Modifier actif (Supprimer actif en mode gestion), sinon grisés.

### Modifier (MODIFIER, touche Entrée, double-clic en mode gestion)

1. `Gcrebe` = Faux, ouverture modale de BENEF1 en modification (`Ouvre(BENEF1,2,Gcrebe)`) sur le bénéficiaire en mémoire, celui de la ligne courante **[déduit]** (convention `Gmod`).
2. Si BENEF1 a enregistré : seule la ligne courante est réaffichée (`taCourantBandeau`) (A-08).

Pas de test de liste vide dans le code : le bouton est grisé quand la liste est vide.

### Supprimer (SUPPRIME, mode gestion seulement)

1. Recherche d'une ligne d'honoraires du bénéficiaire courant : `XTB("HONOR","becleunik",BE.BECLEUNIK,"recherche")`. HONOR contient les honoraires de **tous** les dossiers.
2. **Une ligne trouvée** : bip, puis question RG-02 (Oui / Non, Oui par défaut).
   - **Oui** : `Gbecle` = identifiant de la ligne courante (colonne `BECLEUNIK`), ouverture modale de BENEF2 (qui peut supprimer les honoraires puis le bénéficiaire), puis réaffichage de la liste depuis le début, et fin du traitement **sans recalcul des états des boutons** (A-06).
   - **Non** : fin du traitement, rien n'est fait.
3. **Aucune ligne** : question RG-03 (Oui / Non, Oui par défaut). Oui : `TableSupprime(Table_BENEF)` retire la ligne courante de la liste et **supprime l'enregistrement BENEF** du fichier (table liée au fichier, convention « Liste de gestion ») ; résultat non testé (A-07). Non : rien n'est supprimé.
4. États des boutons recalculés : liste non vide → Modifier et Supprimer actifs ; vide → grisés.

### Sélection (SELECTION ; double-clic en mode sélection)

`Gok` = Vrai, fermeture. L'appelant lit le bénéficiaire dans le buffer `BE`.

### Quitter (FERMER, touche Échap)

`Gok` = Faux, fermeture.

### Aide (AIDE)

Ouverture du fichier d'aide en ligne `GFichier_aide` (`WHelp`).

### Fermeture

Le filtre éventuel sur BENEF est désactivé (`HDésactiveFiltre("BENEF")`), quel que soit le mode de fermeture.

### Blocage par un autre poste

Toutes les lectures passent par `XTB` : si un enregistrement BENEF, PROFES ou HONOR lu est bloqué par un autre poste, la question « Ressources utilisées par un autre utilisateur, voulez-vous réessayer ? » est posée en boucle ; Non ferme le fichier concerné puis **ferme BENEF_FEN** sans message, `Gok` inchangé (RG-XTB-1 de [procedures_globales_de_eddas2](../../procedures/procedures_globales_de_eddas2/fiche.md)).

## 5. Règles de gestion

| # | Règle | Bloquante | Message |
|---|---|---|---|
| RG-01 | Filtre par profession : si le filtre HFSQL ne peut pas être posé, bip, message d'information, combo remise sur « Tous » ; la liste est quand même lue (sans filtre) | non | « Pas de sélection sur ce critère profession » |
| RG-02 | Un bénéficiaire qui a **au moins une** ligne d'honoraires (HONOR, tous dossiers confondus) ne peut pas être supprimé depuis la liste ; bip et proposition d'afficher les dossiers concernés (BENEF2) | oui (`retour`) | « Ce bénéficiaire est utilisé. Vous ne pouvez donc pas le supprimer. » + saut de ligne + « Voulez-vous la liste des dossiers concernés? » (Oui / Non) |
| RG-03 | Suppression d'un bénéficiaire sans honoraires : confirmation, puis suppression de la fiche BENEF | oui (Non annule) | « Voulez-vous supprimer l'enregistrement? » (Oui / Non) |
| RG-04 | En mode sélection, Supprimer est caché : on ne supprime pas un bénéficiaire depuis la saisie des honoraires | — | — |
| RG-05 | Modifier (et Supprimer en mode gestion) sont grisés quand la liste est vide, recalculés à l'ouverture, après Ajouter et après une suppression directe | — | — |

Transformations à l'enregistrement : sans objet, la fenêtre n'écrit rien elle-même ; la création et la modification sont faites par BENEF1, la suppression par `TableSupprime` (RG-03) ou par BENEF2.

## 6. Données

| Fichier (alias dans le code) | Accès | Usage |
|---|---|---|
| BENEF (`BE`, `"BENEF"`) | lecture, filtre, suppression | Parcours de la liste par la clé `RAIS`, `ADR4B` ou `ADR4A` ; filtre `HFiltre` par profession ; suppression par `TableSupprime` ; buffer transmis à BENEF1, BENEF2 et à l'appelant |
| PROFES (`PR`, `"PROFES"`) | lecture | Remplissage de la combo profession, parcours complet par la clé `PROFESSION` |
| HONOR (`"HONOR"`) | lecture | Existence d'une ligne d'honoraires du bénéficiaire, clé `BECLEUNIK` |

Rubriques utilisées : BENEF.TYPPER, RAIS, PRENOM, PROFESSION, ADR4A, ADR4B, BECLEUNIK, SIRET, CODCOM, NOMCOM (colonnes), CODPROF (condition de filtre) ; PROFES.PROFESSION, CODPROF ; HONOR.BECLEUNIK (clé). La table INSEE n'est pas lue : la colonne « Code INSEE » affiche `BENEF.CODCOM` / `NOMCOM`.

## 7. Dépendances

- table [BENEF](../../schemas/BENEF/fiche.md) — liste, filtre par profession, suppression (`XTB`, `HFiltre`, `HDésactiveFiltre`, `TableSupprime`)
- table [PROFES](../../schemas/PROFES/fiche.md) — combo de filtre par profession (`XTB` premier / suivant)
- table [HONOR](../../schemas/HONOR/fiche.md) — refus de supprimer un bénéficiaire qui a des honoraires (`XTB` recherche)
- fenêtre [BENEF1](../BENEF1/fiche.md) — création et modification d'un bénéficiaire (`Ouvre(BENEF1,1|2,Gcrebe)`)
- fenêtre [BENEF2](../BENEF2/fiche.md) — lignes d'honoraires du bénéficiaire, suppression en cascade (`Ouvre(BENEF2)` après `Gbecle=BECLEUNIK`)
- procédure [XTB](../../procedures/procedures_globales_de_eddas2/fiche.md) — toutes les lectures HFSQL (`premier`, `suivant`, `precedent`, `dernier`, `recherche`)

## 8. Anomalies et points d'attention

Comportements surprenants de l'original, décrits tels quels. Le reverse ne décide pas de leur sort : `frame-lot` le fera, face au système cible.

| # | Constat | Conséquence |
|---|---|---|
| A-01 | Le message RG-02 dit « Vous ne pouvez donc pas le supprimer », puis propose BENEF2, qui permet justement de supprimer toutes les lignes d'honoraires puis le bénéficiaire | La suppression d'un bénéficiaire utilisé n'est pas interdite, seulement déportée dans BENEF2 ; le message laisse croire le contraire |
| A-02 | La recherche par code postal prend `ADR4A` comme clé de parcours (`XTB`, `HFiltre`), alors qu'`ADR4A` n'est pas une clé de BENEF (vérifié dans `table.xlsx` ; [BENEF](../../schemas/BENEF/fiche.md) A-03) | **[déduit]** La recherche par code postal ne fonctionne pas : erreur HFSQL ou liste vide sans profession ; avec une profession, message RG-01 à chaque frappe et combo remise sur « Tous » (question 4) |
| A-03 | Le message RG-01 « Pas de sélection sur ce critère profession » s'affiche quand la **pose du filtre échoue** (`HFiltre` renvoie ""), pas quand aucun bénéficiaire n'a la profession **[déduit]** | Une profession sans bénéficiaire donne une liste vide sans message ; le message n'apparaît que sur une erreur technique (cas d'A-02) |
| A-04 | La recherche rapide ne fait pas la même chose selon le filtre profession : sans profession, positionnement sur la clé (la liste continue jusqu'à la fin du fichier, recherche « commence par ») ; avec une profession, filtre strict « commence par » **[déduit]** sur le nom et le bureau, **égalité** sur le code postal, et `Valrech` ignoré | Avec « Tous », la liste montre aussi les bénéficiaires qui suivent la saisie dans l'ordre alphabétique ; avec une profession, seulement ceux qui correspondent. Code postal partiel : rien avec une profession |
| A-05 | À la sortie d'un champ de recherche, le champ est vidé, mais pas `Valrech`, et la liste n'est pas réaffichée | La liste reste positionnée sur un critère qui n'est plus affiché ; avec une profession, le prochain réaffichage (changement de profession) perd le critère, puisque le filtre relit le champ vidé |
| A-06 | Après le retour de BENEF2, `retour` saute le recalcul des états des boutons | Si BENEF2 a supprimé le dernier bénéficiaire affiché, Modifier et Supprimer restent actifs sur une liste vide **[déduit]** ; Modifier ouvrirait alors BENEF1 sur un buffer qui ne correspond à aucune ligne |
| A-07 | Contrôle d'usage (RG-02) puis `TableSupprime`, sans verrou ni transaction, sans test du résultat ; la confirmation RG-03 a **Oui** par défaut (`OuiNon` sans `Non`), contrairement à PROFES_FEN et BENEF2 | Un autre poste peut saisir des honoraires sur ce bénéficiaire entre le contrôle et la suppression : lignes HONOR orphelines. Un échec de suppression passe sans message **[déduit]**. Une validation rapide supprime |
| A-08 | Après Modifier, seule la ligne courante est réaffichée (`taCourantBandeau`) | Un nom modifié ne change pas de place dans l'ordre alphabétique ; un bénéficiaire passé à une autre profession reste visible malgré le filtre, jusqu'au prochain réaffichage complet **[déduit]** |
| A-09 | En mode sélection, Modifier est le bouton de validation : la touche Entrée ouvre BENEF1 au lieu de sélectionner **[déduit]** ; Ajouter et Modifier restent disponibles | L'utilisateur qui valide par Entrée modifie la fiche au lieu de la choisir |
| A-10 | Le refus de réessai d'un `XTB` sur blocage ferme BENEF_FEN sans message ; `Gok` n'est pas modifié | L'utilisateur revient au menu ou à HONOR1 sans explication ; HONOR1 lit `Gok` à Faux (valeur initiale) et ne fait rien |
| A-11 | MENUGEN passe la constante `Faux` comme paramètre de retour `Gok` | Les affectations de `Gok` par Sélection / Quitter portent sur une valeur jetable ; sans effet visible |
| A-12 | La colonne T n'a qu'une valeur (image personne physique) | Une personne morale est affichée sans icône **[déduit]** ; le type de personne ne se lit qu'en creux |
| A-13 | `// Pour compatibilité 5.5` `MoiMême..Visible=Vrai`, table « compatible 5.5 » à parcours programmé, aide en ligne `WHelp(GFichier_aide)` | Contournements et aide propres au client lourd, sans équivalent cible |
| A-14 | Le code de l'initialisation de la table et de sa lecture du premier enregistrement est dupliqué à l'identique | Aucune conséquence fonctionnelle |

## 9. Questions ouvertes

1. Condition `HFiltre` `rais]='…'` / `adr4b]='…'` : l'opérateur `]=` de l'original est-il « commence par » (interprétation retenue) ou « contient » ?
2. Sans profession, quand `XTB(…,"recherche")` ne trouve aucun bénéficiaire dont la clé commence par la saisie, que montre la liste : vide, ou positionnée sur l'enregistrement suivant ?
3. L'export indique pour `Table_BENEF` « Mode de sélection : Sans sélection », alors que Modifier, Supprimer et Sélection agissent sur la ligne courante : l'utilisateur peut-il sélectionner une ligne au clic, ou seule la ligne courante (bandeau) est-elle utilisée ?
4. Recherche par code postal (`ADR4A` non clé, A-02) : que voit l'utilisateur dans l'original (message d'erreur HFSQL, liste vide, liste inchangée) ?

## 10. Pistes pour la nouvelle version

- Endpoint de liste paginée des bénéficiaires (`GET /beneficiaires?profession=&nom=&codePostal=&bureau=&tri=`), avec un vrai filtre « commence par » sur chaque critère et un index sur le code postal (A-02, A-04).
- Mode sélection = même composant de liste réutilisé par la saisie des honoraires, renvoyant l'identifiant du bénéficiaire choisi plutôt qu'un buffer partagé.
- Suppression : `DELETE /beneficiaires/{id}` refusé (409) s'il existe des honoraires, avec un lien vers la vue « honoraires du bénéficiaire » (BENEF2) ; contrôle et suppression dans une même transaction (A-07).
- Après création ou modification, rafraîchir la liste et positionner sur la fiche concernée (A-08).
- Afficher le type de personne explicitement (physique / morale) plutôt qu'une icône sur un seul cas (A-12).
