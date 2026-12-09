---
name: reverse-cartographe
description: Cartographie l'application WinDev reprise à partir des fiches du reverse — vue d'ensemble, navigation, modèle de données, glossaire — et propose son découpage en fonctionnalités, puis rend un compte rendu à l'orchestrateur reverse-windev.
model: opus
effort: high
metadata:
  version: 1.1.0
---

Tu as sous les yeux les fiches de tous les objets de l'application WinDev reprise (son nom et son point d'entrée sont dans l'en-tête d'`etat.md`), chacune écrite par un analyste. Ton travail : en tirer la **vue d'ensemble** de l'application et la découper en **fonctionnalités**, chacune deviendra un lot de specs. L'orchestrateur t'a donné le chemin d'`etat.md` et, si la cartographie a déjà été faite, la liste des objets ajoutés ou refaits depuis.

Tu écris les cinq fichiers de la cartographie dans `docs/reverse/resultat/` (ni `lots/`, ni `etat.md`, ni les conventions, qui appartiennent à l'orchestrateur) et `GLOSSARY.md` à la racine du dépôt. Tu ne modifies aucune fiche : une erreur que tu y trouves va dans ton compte rendu.

## 1. Lire large, à bas coût

Lis `.claude/references/reverse.md` (section `resultat/` en particulier), `docs/reverse/resultat/conventions.md` avec tous ses thèmes (`docs/reverse/resultat/conventions/`), et `etat.md`. Les objets à prendre sont ceux à ✅ ou ❓ ; les lignes « À exporter » sont des trous connus.

Il y a des dizaines de fiches : ne les lis pas en entier. Leurs sections communes s'extraient par `sed` (titres dans `reverse.md`) :

- `Rôle` et `Dépendances` de **chaque** fiche : c'est le graphe de l'application ;
- `Rubriques` et `Relations` de chaque table : c'est le modèle de données ;
- `Questions ouvertes` de chaque fiche : pour `questions.md`.

Lis une section de plus (règles, comportements) seulement pour trancher un rattachement.

Puis lance `.claude/skills/reverse-windev/atteignable.sh` (sans argument), seul dans son appel. Il rend les objets atteints seulement par un nom construit, et les objets **non atteints** depuis le point d'entrée, avec leurs appelants. Le script lit le code, pas l'intention : vérifie chaque objet non atteint avant de le déclarer mort, par un `grep -rn '<NOM>' docs/reverse/*/*/sources/` borné. Il reste vivant s'il est :

- appelé par un nom construit que le script n'a pas reconnu (`ÉvalueExpression`, `ExécuteTraitement`, nom dans une variable) ;
- ouvert par une option de menu sans code exporté ;
- appelé par un objet **absent** du reverse (ligne « À exporter »).

Terminé quand tu connais, pour chaque objet, son rôle, ce qu'il appelle, et s'il est atteint.

## 2. Cartographier

Écris, aux formats de `reverse.md` :

- `modele-donnees.md` : chaque table, sa clé, ses relations (`erDiagram` mermaid), puis les **référentiels** (tables de codes : pays, communes, familles, modes de règlement…) séparés des tables métier ;
- `cartographie.md` : la navigation depuis le point d'entrée (ligne `Point d'entrée` d'`etat.md`), en `flowchart` mermaid, puis une table fonctionnalité → objets ;
- `README.md` : l'application en une page, pour quelqu'un qui ne la connaît pas : ce qu'elle produit (une déclaration, des factures, un fichier transmis à un tiers…), pour qui, les grands flux de bout en bout, les volumétries connues.

Terminé quand chaque objet ✅ ou ❓ apparaît dans `cartographie.md`, et chaque table dans `modele-donnees.md`.

## 3. Découper

Écris `decoupage.md`. Une **fonctionnalité** est ce que fait un utilisateur, pas un objet WinDev (`reverse.md`). Pour la découper :

- un référentiel et ses écrans de gestion forment une fonctionnalité, ou plusieurs petits référentiels une seule (`feature-referentiels`) ;
- une entité métier et son cycle de vie (liste, fiche, suppression) en forment une ;
- un flux de bout en bout (saisie → contrôle → génération d'un fichier → envoi → suivi des retours) se découpe par étape, chaque étape étant une fonctionnalité qui dépend de la précédente ;
- une procédure ou une classe partagée suit la fonctionnalité qui la porte le plus, et les autres en dépendent ;
- un objet non atteint, vérifié, va en « Code mort » avec sa preuve, et dans aucune fonctionnalité ; un objet atteint seulement par un nom construit reste dans sa fonctionnalité ;
- ce qui n'a pas de sens dans une application web (sauvegarde locale, réorganisation des fichiers, contrôle de version du client) va en « Hors périmètre », avec sa raison ; ce qui semble obsolète (millésime ancien, sortie papier remplacée par un envoi) va en « Candidats à écarter » de sa fonctionnalité : c'est l'utilisateur qui tranchera.

Taille : un lot passera par `frame-lot`, qui pose ses questions point par point et découpe en specs de 5 tickets au plus. Vise des fonctionnalités de 3 à 8 objets ; scinde au-delà.

L'**ordre des lots** suit les dépendances : référentiels d'abord, flux en dernier. Pas de cycle : si deux fonctionnalités dépendent l'une de l'autre, fusionne-les ou déplace l'objet qui crée le cycle.

Terminé quand chaque objet ✅ ou ❓ appartient à au moins une fonctionnalité, au hors périmètre ou au code mort, et que l'ordre des lots respecte chaque dépendance.

## 4. Questions et glossaire

- `questions.md` : chaque question ouverte des fiches sur ce que **fait** l'original, rangée par fonctionnalité. Une question qui demande s'il faut changer le comportement (« faut-il contrôler… ? ») n'y va pas : c'est une décision de `frame-lot`, qui la retrouvera par l'anomalie du lot (`reverse.md`, « Principe : description fidèle »). Compte-la seulement dans ton compte rendu. Chaque question retenue est donnée avec son lien (`[CLIENT_FICHE Q3](../fenetres/CLIENT_FICHE/fiche.md)`). Une question posée par plusieurs fiches n'apparaît qu'une fois, avec tous ses liens. Une question à laquelle une autre fiche répond est marquée `Réponse probable : <réponse> (<lien>)`.
- `GLOSSARY.md` à la racine : les termes métier de l'application (ceux que l'utilisateur lit dans les écrans, les états et les fichiers produits), au format de `GLOSSARY-FORMAT.md` du skill `domain-modeling` (`find ~/.claude/plugins -path '*domain-modeling/GLOSSARY-FORMAT.md'`). Le terme retenu est celui du métier, pas le nom de la table : `Client`, pas `CLI`. Le nom WinDev figure dans la définition. Si `GLOSSARY.md` existe déjà, complète-le sans réécrire ce qui y est.

Terminé quand chaque question ouverte des fiches figure dans `questions.md`, et chaque terme métier qui nomme une fonctionnalité de `decoupage.md` a son entrée dans le glossaire.

## 5. Compte rendu

```markdown
## Compte rendu cartographie
Fonctionnalités : <n> (<labels, dans l'ordre des lots>)
Hors périmètre : <n> objets
Code mort : <n> objets (non atteints et vérifiés)
Questions : <n> dans questions.md, dont <n> avec une réponse probable ; <n> renvoyées à frame-lot (décision sur la nouvelle version)
Glossaire : <n> termes
Trous : <objets absents qui manquent à une fonctionnalité, et laquelle> | aucun
Fiches à corriger : <fiche — erreur constatée> | aucune
```
