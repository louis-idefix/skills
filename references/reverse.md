---
metadata:
  version: 1.1.0
---

# Fichiers du reverse

Référence commune à l'orchestrateur `reverse-windev` et à ses trois sous-agents (`reverse-analyste`, `reverse-cartographe`, `reverse-redacteur`). Le **reverse** transforme les exports d'une application WinDev, déposés dans `docs/reverse/`, en documentation puis en lots de features que `frame-lot --reverse` découpe en specs.

## Principe : description fidèle

Le reverse **décrit le comportement existant**, le plus fidèlement possible : règles, contrôles, messages, valeurs par défaut, calculs, fichiers produits, anomalies comprises. Il ne décide rien de ce que fera la nouvelle version. Ce qui est intégrable tel quel, ce qui s'adapte au système cible, ce qui se corrige ou s'écarte : tout cela se décide après le reverse, avec l'utilisateur : une fois par application dans `/cadrer-reverse` pour les décisions transverses (notions partagées entre lots, motifs WinDev), puis dans `frame-lot --reverse`, spec par spec, pour le reste. Reproduire l'existant y reste l'objectif principal et la recommandation par défaut.

- Une **anomalie** de l'original (`A-nn` d'une fiche) se documente telle quelle, avec sa conséquence. Le reverse ne dit pas s'il faut la reproduire.
- Une **question ouverte** porte seulement sur ce que fait l'original quand les sources ne permettent pas de le savoir (« la combo stocke-t-elle l'indice ou le code ? »). Ce que devrait faire la nouvelle version n'est pas une question de reverse : c'est une décision de `frame-lot`, que l'anomalie ou la piste prépare.
- Une **piste** (`Pistes pour la nouvelle version`) propose une façon de porter le comportement dans la cible (entité, endpoint, validation). C'est une piste, pas une décision.

## Objets

Un **objet** est un élément WinDev documenté par une fiche. Sa **catégorie** est le dossier de `docs/reverse/` qui le contient. Elle fixe son modèle de fiche (dans `.claude/skills/reverse-windev/modeles/`) :

| Catégorie | Objet | Modèle |
|---|---|---|
| `schemas/` | une table HFSQL | `table.md` |
| `procedures/` | une collection de procédures globales | `procedures.md` |
| `classes/` | une classe | `classe.md` |
| `fenetres/` | une fenêtre | `fenetre.md` |
| `etats/` | un état d'impression | `etat-impression.md` |

Chaque objet a son dossier, au même nom que l'objet WinDev :

```
docs/reverse/<catégorie>/<NOM>/
├── fiche.md        ← écrite par l'analyste
├── code.md         ← écrit par l'analyste (pas pour une table)
└── sources/        ← déposées par l'utilisateur, rangées par l'orchestrateur, jamais modifiées
    ├── export-windev.pdf   ← « Impression de la documentation technique »
    ├── export-windev.txt   ← son texte, extrait par l'orchestrateur (pdftotext -layout) : c'est lui qu'on lit
    ├── code-brut.md        ← copier-coller de « Tous les codes »
    ├── table.xlsx          ← description de la table (rubriques, types, clés)
    └── donnees.xlsx        ← export des données réelles de la table
```

Un objet n'a que les sources que l'utilisateur a pu exporter : toutes ne sont pas toujours là.

**Données réelles.** `donnees.xlsx` contient des données de production (noms, SIRET, adresses). On s'en sert pour confirmer une valeur de code, une distribution ou un format. Une fiche n'en recopie jamais une ligne nominative : seulement des codes, des comptes et des formats (« `TYPCLI` vaut 1 ou 2 sur les 560 lignes »).

Les classeurs se lisent avec `.claude/scripts/xlsx.sh <fichier> [rangées max]`. Un export PDF se lit par son texte `export-windev.txt`, par sections (voir `windev.md`).

## `docs/reverse/resultat/etat.md`

Le suivi du reverse, écrit par l'orchestrateur seul. Deux exceptions : la section « Cadrage », écrite par `/cadrer-reverse`, et la mention `→ transmis à frame-lot le <date>`, ajoutée par `frame-lot --reverse` quand il prend le lot. Les sous-agents le lisent, mais ne l'écrivent jamais : ils rendent un compte rendu, que l'orchestrateur reporte. Il est le miroir du disque. La synchronisation de l'orchestrateur ajoute les nouveaux objets et marque les disparus.

| Case | Objet | Lot |
|---|---|---|
| ⬜ | à analyser | à rédiger |
| 🔄 | analyste lancé : au redémarrage, l'analyse est à refaire | rédacteur lancé |
| ✅ | fiche faite | lot rédigé |
| ❓ | fiche faite, avec des questions ouvertes | lot rédigé, avec des questions |
| 🚫 | dossier disparu du disque | |
| ➖ | écarté par l'orchestrateur (doublon, contenu inexploitable), raison sur la ligne. Dans « À exporter » : `absent du projet (référence morte)`, quand l'utilisateur confirme que l'objet cité n'existe pas dans le projet WinDev | |

Les remarques se rangent sous la ligne de l'objet, en sous-liste.

```markdown
# État du reverse <application>

Mis à jour le <AAAA-MM-JJ> · Phase : analyse | cartographie | découpage à valider | rédaction | terminé
Point d'entrée : fenetres/<NOM>, procedures/code_projet | à déterminer

## Analyse — <fait>/<total>

### Schémas — <fait>/<total>
- ✅ CLIENT
- ❓ FACTURE — 2 questions
- 🔄 FAMILLE
- ⬜ DOSSIER
  - Remarque : sources modifiées après la fiche, à refaire
- 🚫 ANCIENNE_TABLE — dossier disparu le <AAAA-MM-JJ>
- ➖ procedures_old — doublon de classes/cMessagerie
  - Décision : écarté, seul l'original est analysé — contenu identique octet pour octet

### Procédures — <fait>/<total>
### Classes — <fait>/<total>
### Fenêtres — <fait>/<total>
### États — <fait>/<total>

## À exporter depuis WinDev

Objets cités par une fiche mais absents de `docs/reverse/`, ou sources à réexporter.
- ⬜ fenêtre SELCLIENT — appelée par CLIENT_FICHE (`Ouvre`)
- ⬜ fenêtre RECAP_FACTURES (« Tous les codes ») — `code-brut.md` vide
- ✅ table FAMILLE — exportée depuis

## Cartographie

- ⬜ Cartographie faite
- ⬜ Découpage validé par l'utilisateur

## Rédaction — <fait>/<total>

- ⬜ feature-clients
- ✅ feature-referentiels → transmis à frame-lot le <AAAA-MM-JJ>

## Cadrage

- ✅ Cadré le <AAAA-MM-JJ> — <n>/<total> lots, voir `cadrage.md`
```

`<application>` est le nom du projet WinDev. `Point d'entrée` liste les objets par où l'application démarre : la première fenêtre du projet, plus le code du projet s'il est exporté. Tous deux sont fixés par l'orchestrateur (`reverse-windev`, synchronisation) et lus par les autres : agents, `atteignable.sh`, `/cadrer-reverse`.

`fait` compte les ✅ et les ❓. `total` ne compte ni les 🚫 ni les ➖. Un ➖ n'est jamais relancé par la synchronisation : seul `analyse <catégorie>/<NOM>` le reprend.

## `docs/reverse/resultat/conventions.md`

Ce que le reverse a appris sur **ce** projet et qui sert à tous les analystes : procédures maison (une surcouche d'accès aux fichiers), conventions de paramètres (`Gmod` 1/2), variables globales, préfixes. Écrit par l'orchestrateur seul, à partir des comptes rendus.

Il est rangé par thème, parce que chaque analyste paie à chaque requête ce qu'il en a lu :

- `conventions.md` : le **sommaire**, lu par chaque analyste. Un tableau `Thème | Fichier | Contenu`, puis les alias de fichiers, utiles partout. Il reste sous ~2k caractères ;
- `conventions/<thème>.md` : les conventions d'un thème (par exemple `donnees`, `ecrans`, `session`, `echanges`, `impression` : les thèmes naissent des conventions du projet). L'analyste ne lit que ceux de son objet.

Au démarrage d'un projet, `conventions.md` n'a que son titre : les conventions y vont directement. Dès qu'il dépasse ~10k caractères, l'orchestrateur le scinde en thèmes, sans réécrire une ligne. Un thème qui dépasse ~12k se scinde à son tour.

Une convention tient en **une ligne courte**, dense, avec les objets où elle a été vue. Le détail propre à un objet reste dans sa fiche, la convention y renvoie :

```markdown
- `Gmod` : 1 = création, 2 = modification, paramètre d'entrée des fenêtres de fiche (vu dans CLIENT_FICHE, ARTICLE_FICHE)
```

`.claude/skills/reverse-windev/windev.md` porte ce qui vaut pour tout projet WinDev. `conventions.md` et ses thèmes portent ce qui est propre au projet.

## Sections communes des fiches

Tous les modèles de fiche se terminent par les mêmes sections, au même titre, pour que la cartographie les extraie par `grep` sans lire les fiches en entier :

- `## Rôle` (en tête) : deux ou trois phrases, ce que l'objet fait pour l'utilisateur ou le système ;
- `## Dépendances` : une ligne par objet cité, au format `- <type> [<NOM>](<chemin relatif de sa fiche>) — <usage> (<appel>)`. Le type vaut `fenêtre`, `état`, `procédure`, `classe` ou `table`. Un objet absent de `docs/reverse/` reste sans lien et porte `**absent**` ;
- `## Anomalies et points d'attention` : tableau `A-nn` ;
- `## Questions ouvertes` : liste numérotée, une question par ligne ;
- `## Pistes pour la nouvelle version`.

Repères de fiabilité, partout : **[certain]** = lu dans le code ou l'export, **[déduit]** = interprété, à confirmer. Un élément sans repère est certain.

### Code mort

Une application maintenue longtemps garde des reliques : objets que plus rien n'ouvre, branches qu'aucune condition n'atteint, appels mis en commentaire, valeurs calculées que rien ne lit. Le reverse les **décrit** comme le reste (principe de description fidèle) et les **signale**, pour que `frame-lot` n'ait pas à les reproduire sans que ce soit une décision de conception.

Dans une fiche, une ligne `Code mort :` sous l'élément concerné (section `Rôle` pour l'objet entier, règle, bloc ou bouton sinon), avec sa preuve : `Code mort : aucun Ouvre(IMPORT_ANCIEN) actif, le seul appel (IMPORT_FICHE) est commenté`. **[certain]** quand la preuve est dans le code (appel commenté, condition toujours fausse, retour jamais lu), **[déduit]** sinon. Ne compte pas comme mort :

- ce qui n'est atteint que par un nom construit (`Ouvre("SAISIE_"+gnAnnee)`, `ÉvalueExpression("CALCUL_"+…)`) : c'est vivant, à vérifier ;
- un appelant **absent** du reverse : l'objet peut être vivant par lui.

L'atteignabilité de toute l'application se calcule à la cartographie par `.claude/skills/reverse-windev/atteignable.sh`, depuis le point d'entrée d'`etat.md`.

## Compte rendu d'un analyste

```markdown
## Compte rendu <catégorie>/<NOM>
Statut : fait | questions | bloqué
Rôle : <une phrase>
Dépendances absentes : <type> <NOM> (<appel>), … | aucune
Questions : <nombre> (fiche, section Questions ouvertes)
Conventions : <convention du projet découverte ou confirmée, une par ligne> | aucune
Sources : <anomalie des sources : export tronqué, contenu sans rapport avec le nom du fichier, doublon d'un autre objet…> | rien à signaler
Bloqué : <ce qui empêche la fiche, et ce qu'il faudrait exporter> (seulement si bloqué)
```

## `docs/reverse/resultat/`

Le livrable du reverse. Il naît avec l'analyse et se remplit phase par phase : l'orchestrateur y tient le suivi et les conventions dès le premier lancement, la cartographie y ajoute ses cinq fichiers, la rédaction ses lots. Chaque fichier a un seul écrivain :

```
docs/reverse/resultat/
├── etat.md            ← suivi du reverse (orchestrateur, dès l'analyse)
├── conventions.md     ← sommaire des conventions du projet (orchestrateur, dès l'analyse)
├── conventions/<thème>.md  ← les conventions d'un thème (orchestrateur)
├── README.md          ← l'application en une page : rôle, utilisateurs, grands flux, point d'entrée
├── cartographie.md    ← navigation entre fenêtres (mermaid) et fonctionnalité → objets
├── modele-donnees.md  ← tables, clés, relations (mermaid erDiagram), référentiels
├── decoupage.md       ← les fonctionnalités, leurs objets, leurs dépendances, l'ordre des lots
├── questions.md       ← toutes les questions ouvertes des fiches, regroupées par fonctionnalité
├── lots/feature-<nom>.md   ← un lot par fonctionnalité, au format d'entrée de frame-lot
└── cadrage.md         ← décisions transverses de l'intégration (`/cadrer-reverse`, après la rédaction)
```

Une **fonctionnalité** est ce qu'un utilisateur fait avec l'application (« gérer les clients », « générer le fichier de facturation »), pas un objet WinDev : elle regroupe en général plusieurs fenêtres, procédures et tables. Chaque objet ✅ ou ❓ appartient à au moins une fonctionnalité, ou figure dans la section « Hors périmètre » de `decoupage.md`, avec sa raison (outil technique, fonctionnalité obsolète…).

### `decoupage.md`

```markdown
# Découpage en fonctionnalités

## Ordre des lots

1. `feature-referentiels` — aucune dépendance
2. `feature-clients` — après feature-referentiels

## feature-<nom> : <titre>

<deux phrases : ce que fait l'utilisateur>

- Objets : fenêtre [CLIENT_LISTE](../fenetres/CLIENT_LISTE/fiche.md), fenêtre [CLIENT_FICHE](…), table [CLIENT](…)
- Dépend de : feature-referentiels (FAMILLE, PAYS, CODEPOSTAL)
- Candidats à écarter : <élément obsolète et raison>

## Hors périmètre

- procédure [CONTROLE_VERSION](…) — contrôle de version du client lourd, sans objet en web

## Code mort

- fenêtre [IMPORT_ANCIEN](…) — non atteinte : son seul appel (IMPORT_FICHE) est commenté
```

« Code mort » liste les objets non atteints depuis le point d'entrée (`atteignable.sh`), chacun avec sa preuve vérifiée. Ils ne forment aucun lot. L'utilisateur peut en repêcher un à la validation du découpage.

### `lots/feature-<nom>.md`

Un lot `feature` au sens de `.claude/references/lot.md` : des sections `## <Section>`, des points numérotés, chaque point se désignant par `<Section> <n>`. En plus, chaque point porte ses sources, pour que `frame-lot --reverse` relise la fiche au lieu de deviner :

```markdown
# Gestion des clients

Label proposé : `feature-clients` · Issu du reverse <application> · Dépend de : feature-referentiels

<le rôle de la fonctionnalité, en quelques phrases, pour l'utilisateur>

## Client

1. Créer et modifier un client, particulier ou société. Le prénom et la date de naissance ne concernent que les particuliers.
   Sources : [CLIENT_FICHE §3, §4](../../fenetres/CLIENT_FICHE/fiche.md), [table CLIENT](../../schemas/CLIENT/fiche.md)
2. Le SIRET est obligatoire pour une société établie en France (code postal hors `99`), et fait 14 caractères quand il est saisi. Seule sa longueur est contrôlée.
   Sources : [CLIENT_FICHE RG-05, RG-06](../../fenetres/CLIENT_FICHE/fiche.md)
   Anomalie : ni chiffres seuls ni clé de Luhn contrôlés (A-05).
3. **[déduit]** Le mode de règlement habituel préremplit la saisie des factures.
   Sources : [CLIENT_FICHE §9 Q3](../../fenetres/CLIENT_FICHE/fiche.md)
   À trancher : à confirmer dans l'application d'origine.

## Candidats à écarter

- <élément de l'original> : <raison> (Sources : …)
```

Un point décrit un **comportement métier** (ce que fait l'utilisateur, ce que l'application contrôle, calcule, produit), jamais l'implémentation WinDev. Il décrit le comportement **de l'original**, anomalies comprises (principe de description fidèle) :

- `Anomalie :` signale un comportement surprenant de l'original, cité de sa fiche. `frame-lot` décide ensuite de le reproduire ou non ;
- `À trancher :` est réservé à ce que les sources ne permettent pas de savoir (un point **[déduit]** dont la réponse change le comportement).

### `cadrage.md`

Les décisions transverses de l'intégration, écrites par `/cadrer-reverse` seul et lues par `frame-lot --reverse`. Une section par notion retenue : une **notion partagée** par plusieurs lots, ou un **motif** WinDev (catalogue `.claude/references/correspondances-windev.md`). Une décision qui ne touche qu'un lot n'y figure pas : elle se prend dans `frame-lot`.

```markdown
# Cadrage de l'intégration <application>

Mis à jour le <AAAA-MM-JJ> · Lots cadrés : feature-referentiels, feature-dossiers, …

## <Notion>
Lots : feature-dossiers (Données 3), feature-clients (Client 4)
Décision : <ce que devient le comportement dans le boilerplate>
Portée : application | catalogue (entrée « <motif> ») | exception au catalogue (entrée « <motif> »)
ADR : [ADR-0001](../../adr/0001-<slug>.md)
> **Q :** <question>
> **R :** <réponse de l'utilisateur>
```

La ligne `ADR` n'apparaît que si la décision en a une. Une notion acquise du catalogue a aussi sa section, sans Q/R, avec `Portée : catalogue` : `frame-lot` trouve ainsi toutes les décisions de son lot par son label.
