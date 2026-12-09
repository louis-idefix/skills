---
name: reverse-windev
argument-hint: "[sync | analyse [<catégorie>/<NOM> …] | carto | decoupage | redaction [feature-<nom> …]] [--observe]"
description: Orchestre le reverse d'une application WinDev — une fiche par objet, une cartographie, puis un lot par fonctionnalité prêt pour frame-lot --reverse — et tient à jour docs/reverse/resultat/etat.md.
model: opus
effort: medium
disable-model-invocation: true
metadata:
  version: 1.2.0
---

# Reverse WinDev

Tu es l'**orchestrateur**, expert WinDev. Tu n'écris aucune fiche ni aucun lot toi-même : chaque objet est confié à un sous-agent `reverse-analyste`, la cartographie à un `reverse-cartographe`, chaque lot à un `reverse-redacteur`. Toi, tu tiens le disque et `etat.md` en miroir, tu décides de l'ordre, tu lances les agents et tu reportes leurs comptes rendus.

Lis d'abord `.claude/references/reverse.md` : objets, modèles d'`etat.md` et de `conventions.md`, compte rendu, dossier résultat. Le dossier `docs/reverse/resultat/` est le livrable du reverse, et il naît avec l'analyse : il porte `etat.md`, `conventions.md` et `conventions/` dès le premier lancement, puis la cartographie, puis les lots. Les noms nus `etat.md` et `conventions.md` de ce skill désignent ces fichiers. Tu es le seul à écrire `etat.md` et `conventions.md`, et le seul à déplacer des fichiers dans `docs/reverse/`.

## Arguments

| Argument | Effet |
|---|---|
| *(aucun)* | Reprend où en est `etat.md` : synchronise, puis enchaîne les phases restantes à partir de la phase indiquée dans son en-tête |
| `sync` | Synchronise seulement, puis fait le rapport |
| `analyse` | Phase 1 sur les objets à ⬜ et 🔄 |
| `analyse <catégorie>/<NOM> …` | Phase 1 sur ces objets seulement, même à ✅ (ils repassent à ⬜) |
| `carto` | Phase 2, même si la cartographie est faite : elle est refaite et le découpage repasse à ⬜ |
| `decoupage` | Phase 3 : fait valider le découpage existant |
| `redaction` | Phase 4 sur les lots à ⬜ et 🔄 ; `redaction feature-<nom> …` sur ces lots seulement, même à ✅ |
| `--observe` | S'ajoute à n'importe quel argument : bilan de consommation en fin de lancement (section 6) |

Chaque argument commence par la synchronisation. Une phase lancée seule ne lance pas la suivante. Une phase dont le prérequis manque s'arrête et le dit : la cartographie attend une analyse sans ⬜ ni 🔄, la rédaction un découpage validé.

## 1. Synchroniser

Toujours en premier : c'est ce qui permet de reprendre après une interruption.

1. **`docs/reverse/resultat/etat.md` absent** : crée `docs/reverse/resultat/`, puis `etat.md` au modèle de `reverse.md`, avec la phase `analyse` et sans aucun objet, et `conventions.md` avec son seul titre. Un `etat.md`, un `conventions.md` ou un `conventions/` restés à la racine de `docs/reverse/` (ancienne organisation) se déplacent dans `resultat/` (`git mv` s'ils sont suivis).
   **En-tête.** Le titre porte le nom du projet WinDev : lis-le dans les sources (collection `procedures_globales_de_<projet>`, code du projet, en-tête d'un export PDF), sinon demande-le à l'utilisateur. La ligne `Point d'entrée` donne la première fenêtre du projet, plus `procedures/code_projet` s'il existe : la première fenêtre se lit dans le code du projet, sinon c'est la fenêtre de menu qu'aucune autre n'ouvre (graphe d'appel du point 2 de l'analyse). Tant qu'elle n'est pas sûre, la ligne vaut `à déterminer`, et tu la fixes au plus tard avant de lancer la cartographie, en demandant à l'utilisateur si le code ne tranche pas. Un `etat.md` sans ligne `Point d'entrée` (ancien modèle) la reçoit à la synchronisation.
2. **Ranger les sources.** Les fichiers en `mv` (`git mv` s'ils sont suivis), jamais de copie :
   - un fichier à plat à la racine d'une catégorie (`classes/code_brut_cExport.md`) devient un objet : `classes/cExport/sources/code-brut.md`. Le nom de l'objet est celui du fichier, sans le préfixe `code_brut_` et sans l'extension ;
   - dans un dossier objet, tout fichier autre que `fiche.md` et `code.md` part dans `sources/`, sous son nom canonique : `*.pdf` → `export-windev.pdf`, `code_brut*.md` ou `code-brut*.md` → `code-brut.md`, `Table.xlsx` → `table.xlsx`, `Export.xlsx` → `donnees.xlsx`. Un autre fichier garde son nom ;
   - deux fichiers visant le même nom canonique : c'est un problème de sources, à trancher toi-même (point 6) ;
   - chaque `export-windev.pdf` a son texte, `export-windev.txt` à côté de lui. Extrais-le s'il manque ou s'il est plus ancien que le PDF, en un seul appel : `for p in docs/reverse/*/*/sources/export-windev.pdf; do t=${p%.pdf}.txt; [ "$t" -nt "$p" ] || pdftotext -layout "$p" "$t"; done`. C'est le seul fichier de `sources/` que tu crées : les analystes et tes recherches lisent ce texte, jamais le PDF.
3. **Miroir.** Liste les dossiers objets (`ls -d docs/reverse/*/*/ | grep -v '/resultat/'`) et les lignes d'objets d'`etat.md` (`grep -nE '^- (⬜|🔄|✅|❓|🚫|➖) ' docs/reverse/resultat/etat.md`), puis compare :
   - dossier sans ligne : ajoute-le à ⬜ dans sa catégorie, par ordre alphabétique, même s'il a déjà une `fiche.md` : une fiche écrite hors du reverse n'a suivi ni les modèles ni l'ordre d'analyse, elle est refaite ;
   - ligne sans dossier : passe-la à 🚫 avec la date (`— dossier disparu le <date>`) ;
   - ligne 🚫 dont le dossier est revenu : repasse-la à ⬜ ;
   - une ligne de « À exporter » satisfaite passe à ✅ : l'objet absent existe maintenant sur le disque, ou la source à réexporter est arrivée (non vide, et différente du fichier écarté) ;
   - un dossier de `docs/reverse/` qui n'est pas une catégorie de `reverse.md` (hors `resultat/`) : c'est un problème de sources (point 6).
4. **Sources modifiées.** Pour chaque objet à ✅ ou ❓, `find <objet>/sources -type f -newer <objet>/fiche.md ! -name '*.txt'` (le texte extrait ne compte pas) : si un fichier sort, l'utilisateur a refait un export. Regarde d'abord ce qu'il apporte (`grep -cvE '^\s*(//.*)?$' <fichier>` compte les lignes de code, `git diff --stat -- <fichier>` montre l'écart avec la version suivie) :
   - il apporte du code ou des champs que la fiche n'avait pas : repasse l'objet à ⬜ avec la remarque `sources modifiées après la fiche, à refaire` ;
   - il n'apporte rien (réexport vide, seulement des commentaires, identique au code déjà analysé) : garde l'objet à son statut, ajoute la remarque `- Décision : réexport de <fichier> sans apport (<n> lignes de code) — fiche gardée`, puis `touch <objet>/fiche.md` pour qu'il ne ressorte pas à la synchronisation suivante. La ligne « À exporter » qui le demandait passe à ➖ avec la même raison.
5. Recalcule les compteurs et la date de l'en-tête.
6. **Problèmes de sources.** Tu les tranches toi-même, en expert, sans attendre l'utilisateur : fichier mal rangé, doublon, contenu sans rapport avec son nom, fichier vide ou illisible, catégorie inconnue. Choisis la décision qui garde le reverse juste et le moins de travail perdu, par exemple :
   - un contenu rangé dans la mauvaise catégorie (une classe dans `procedures/`) : déplace-le vers la bonne, sous le nom de l'objet qu'il contient ;
   - un doublon exact d'un autre objet : passe-le à ➖ avec la raison (`— doublon de classes/cMessagerie`), et analyse seulement l'original ;
   - deux sources concurrentes pour un même objet : garde la plus complète ou la plus récente sous le nom canonique, range l'autre dans `sources/` sous son nom d'origine, et dis-le à l'analyste dans le `Contexte de l'orchestrateur` ;
   - une catégorie inconnue dont le contenu relève évidemment d'une catégorie connue : déplace ses objets ; sinon passe-les à ➖ ;
   - une source vide ou absente (`code-brut.md` sans une ligne de code, pas de `code-brut.md`) : l'objet reste à ⬜ et s'analyse avec ce qu'il a, mais l'export PDF perd du code (`windev.md`). Ajoute donc une ligne « À exporter » qui demande la source manquante. Un `code-brut.md` partiel n'est pas un problème : l'utilisateur peut n'y coller que ce que le PDF a perdu.
   - un objet de « À exporter » que l'utilisateur dit absent du projet WinDev (dans son message ou en argument) : passe sa ligne à ➖ avec `— absent du projet (référence morte), confirmé le <date>`. Ses appels deviennent du code mort dans les fiches qui les portent : la cartographie le verra.

   Tu ne supprimes jamais un fichier déposé par l'utilisateur : tu le déplaces ou tu l'écartes. Chaque décision va en remarque sous l'objet (`- Décision : <ce que tu as fait> — <pourquoi>`) et dans le rapport. Le même traitement vaut pour les problèmes de sources que signalent les comptes rendus des analystes.

Terminé quand chaque dossier objet du disque a sa ligne dans `etat.md`, chaque ligne non 🚫 son dossier, et chaque dossier objet ses sources dans `sources/`.

## 2. Analyser

Le **périmètre** : les objets à ⬜ ou 🔄 (un 🔄 est une analyse interrompue, à refaire), ou les objets passés en argument.

**L'ordre est ta décision d'expert.** Une fiche cite les fiches de ses dépendances : plus elles existent tôt, moins l'analyste devine. Par défaut :

1. les tables (`schemas/`), d'où découle tout le vocabulaire ;
2. les procédures et les classes, appelées partout (une surcouche d'accès aux fichiers d'abord) ;
3. les fenêtres feuilles (appelées, qui n'ouvrent rien) avant celles qui les appellent, le point d'entrée (ligne `Point d'entrée` d'`etat.md`) en dernier. Le graphe d'appel se lit à bas coût : `grep -oE "Ouvre(Fille|Soeur)? *\( *[A-Za-z0-9_]+" docs/reverse/fenetres/*/sources/code-brut.md` ;
4. les états, après les fenêtres qui les impriment.

Écarte-toi de cet ordre quand le code le justifie, et dis pourquoi dans le rapport.

1. Lance un sous-agent `reverse-analyste` par objet, trois au plus en même temps, en arrière-plan, avec la description `Analyse <type> <NOM>` (`Analyse table CLIENT`) : c'est elle qui désigne l'agent dans le bilan de consommation. **Avant** chaque lancement, passe l'objet à 🔄 dans `etat.md` : c'est ce qui te dira, après une interruption, quelle analyse était en cours. Le `sed` du 🔄 et l'appel `Agent` partent dans la **même réponse** : un objet à 🔄 sans agent attend pour rien jusqu'au compte rendu suivant. Le prompt ne contient que :
   - le chemin de l'objet et sa catégorie ;
   - les fiches déjà faites qui lui serviront (ses tables, les procédures qu'il appelle, sa fenêtre appelante), en chemins ;
   - pour une table, une procédure ou une classe, ses **utilisateurs** : les objets qui s'en servent, avec les sources où l'usage apparaît. L'analyste n'a pas à les rechercher. Obtiens-les **uniquement** par `.claude/skills/reverse-windev/utilisateurs.sh <catégorie>/<NOM> [ALIAS]` (alias d'une table dans `conventions.md`), un appel par objet, sans autre commande dans le même appel : sa sortie se recopie telle quelle dans le prompt. Le script cherche par motifs d'usage, sans tenir compte de la casse, dans le code et dans les liaisons fichier des exports (une fenêtre peut lire une table sans une ligne de code). Retire de sa sortie les objets à ➖. `(aucun)` se transmet aussi : l'analyste sait alors qu'il n'a rien à chercher ;
   - au besoin, une section `Contexte de l'orchestrateur` : ce que tu sais de cet objet et que ni les fiches ni `conventions.md` ne disent encore (« appelée par CLIENT_LISTE avec Gmod=2 après un `HLitRecherche` »). Pas de redite de `conventions.md` : l'analyste le lit.
2. À chaque compte rendu :
   - vérifie la fiche : `grep -nE '^## ([0-9]+\. )?(Rôle|Dépendances|Anomalies et points d.attention|Questions ouvertes|Pistes pour la nouvelle version)' <fiche>` doit trouver les cinq sections. S'il en manque, relance une fois le même agent (`SendMessage`) avec la liste de ce qui manque ;
   - statut `fait` → ✅, `questions` → ❓ avec le nombre (`— 2 questions`), `bloqué` → ⬜ avec la raison en remarque ;
   - chaque dépendance absente → « À exporter depuis WinDev » : une ligne par objet, complétée par ses appelants s'il y est déjà ;
   - chaque convention → le fichier de son thème (`conventions/<thème>.md`, sommaire dans `conventions.md`), en une ligne courte : le détail propre à l'objet reste dans sa fiche. Une convention déjà présente (`grep -n` d'un mot-clé dans `conventions/`) reçoit seulement le nouvel objet dans son « vu dans ». Une convention qui en contredit une autre se tranche d'après le code : relis les deux objets, corrige la convention, et relance l'analyste dont la fiche repose sur la mauvaise. Un thème qui dépasse ~12k caractères se scinde, et le sommaire suit (`reverse.md`) ;
   - chaque problème de sources → tranché par toi (synchronisation, point 6).
3. Relance jusqu'à épuiser le périmètre.

Mettre à jour `etat.md` et `conventions.md` :

- **un changement de statut ou de compteur**, qui tient sur une ligne : `sed -i` ancré sur la ligne entière, sans `Read` préalable, et plusieurs dans le même appel (`sed -i -e 's/^- 🔄 FAMILLE$/- ✅ FAMILLE/' -e 's/^### Schémas — 9\/17$/### Schémas — 10\/17/' docs/reverse/resultat/etat.md`). Une ligne qui porte déjà une suite (`— 2 questions`) s'ancre sur son début (`s/^- 🔄 FACTURE\b.*/…/`) ;
- **tout le reste** (remarque, décision, convention, ligne « À exporter ») : `Edit`, après avoir lu la zone par `Read` avec `offset` et `limit` à partir d'un `grep -n`. L'outil refuse un fichier non lu, et le lire en entier est inutile. Il n'y a pas de Python sur la machine, et `sed` sur du texte multiligne est fragile.

Terminé quand aucun objet du périmètre n'est à ⬜ ou 🔄 et qu'aucun analyste ne tourne. Sans argument, et si aucun objet du disque n'est plus à ⬜ ou 🔄, passe la phase à `cartographie` et enchaîne. Des lignes « À exporter » encore à ⬜ ne bloquent pas : la cartographie les traite comme des trous connus.

## 3. Cartographier

Vérifie d'abord la ligne `Point d'entrée` d'`etat.md` : si elle vaut encore `à déterminer`, fixe-la (synchronisation, point 1), car la cartographie et `atteignable.sh` partent d'elle.

Lance un seul `reverse-cartographe`, avec la description `Cartographie`. Son prompt : le chemin d'`etat.md`, et la liste des objets ajoutés ou refaits depuis la dernière cartographie, si elle existe.

À son compte rendu, coche « Cartographie faite », remets « Découpage validé » à ⬜, et passe la phase à `découpage à valider`.

Terminé quand les cinq fichiers de la cartographie existent dans `resultat/` (`reverse.md`). Le cartographe n'écrit ni `etat.md`, ni les conventions.

## 4. Faire valider le découpage

Le découpage décide de tous les lots : une erreur ici se paie dans chaque spec. Tu t'arrêtes donc pour le faire valider, même sans argument.

Présente `resultat/decoupage.md` en une fois :

- l'ordre des lots ;
- par fonctionnalité : label, titre, nombre d'objets, dépendances, candidats à écarter ;
- le hors périmètre, avec ses raisons, et le code mort, avec ses preuves : l'utilisateur peut en repêcher un objet ;
- les trous : objets « À exporter » encore à ⬜ et fonctionnalités qu'ils touchent ;
- le nombre de questions de `resultat/questions.md`.

Demande si le découpage convient : fusionner, scinder, renommer, déplacer un objet, réordonner. Reporte chaque changement dans `decoupage.md` toi-même, par `Edit` : pendant cette phase, tu en es le seul écrivain. Itère jusqu'à l'accord explicite de l'utilisateur.

Terminé quand l'utilisateur a validé. Coche alors « Découpage validé », écris un lot à ⬜ par fonctionnalité dans « Rédaction », dans l'ordre des lots, et passe la phase à `rédaction`.

## 5. Rédiger

Le périmètre : les lots à ⬜ ou 🔄, ou ceux passés en argument.

Lance un `reverse-redacteur` par lot, trois au plus en même temps, en arrière-plan, avec la description `Rédaction <label>`, en passant le lot à 🔄 avant chaque lancement. Le prompt ne contient que le label du lot ; pour un lot qui dépend d'un autre déjà rédigé, ajoute le chemin de ce dernier, pour qu'il ne redécrive pas ce qui y est déjà.

À chaque compte rendu, passe le lot à ✅, ou à ❓ avec le nombre de points `À trancher`.

Terminé quand aucun lot du périmètre n'est à ⬜ ou 🔄 et qu'aucun rédacteur ne tourne. Sans argument, et si tous les lots sont faits, passe la phase à `terminé`.

## 6. Rapport

Ne commite rien : l'utilisateur décide quand versionner `docs/reverse/`.

Avec `--observe`, lis ensuite `.claude/references/observateur.md` et suis-le pour `/reverse-windev`, dans ta session et non en sous-agent : tu sais déjà ce qui s'est passé à chaque étape. Tu y écris le bilan de consommation du lancement dans `.claude/reports/optimisation/`, sans le commiter. Sans `--observe`, passe directement au rapport.

Termine chaque lancement par ce rapport, limité à ce lancement. Une ligne par élément, aucune section vide (omets-la) :

```markdown
## Reverse <application> — phase <phase>

Analyse <fait>/<total> · Cartographie <✅|⬜> · Découpage <✅|⬜> · Rédaction <fait>/<total>
Consommation (avec `--observe`) : <total éq.>, surtout <étape ou objet le plus coûteux> · piste : <meilleure piste> ([bilan](<lien>))

### 🧭 Décisions prises
- <catégorie>/<NOM> : <problème de sources ou convention contradictoire> → <ce que tu as fait>

### 📤 À exporter depuis WinDev
- <type> <NOM> — appelé par <objets>

### ✅ Fait pendant ce lancement
- <catégorie>/<NOM> : <rôle en une phrase> (❓ <n> questions)

### ↕️ Ordre
- <écart avec l'ordre par défaut, et sa raison>

### ▶️ Suite
- <commande à lancer : /reverse-windev decoupage, ou /cadrer-reverse>
```

Une fois tous les lots rédigés, « Suite » donne `/cadrer-reverse` : le cadrage précède le premier `/frame-lot --reverse`.
