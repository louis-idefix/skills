---
name: frame-lot
argument-hint: "<chemin du fichier du lot> [--reverse] [--observe]"
description: Transforme un lot (retours de test ou description de features) en specs et tickets GitHub, après une revue question par question (décisions autonomes avec --reverse), puis écrit l'état, la recette et les remontées boilerplate du lot.
model: opus
effort: high
disable-model-invocation: true
metadata:
  version: 1.5.2
---

# Lot → specs → tickets

Lis d'abord `.claude/references/lot.md` : il définit le **lot**, son label, son dossier et le modèle de chaque fichier que ce skill écrit (`etat.md`, `recette.md`, `boilerplate.md`). Le skill fait passer chaque point du lot par une **spec**, puis par ses **tickets**, et écrit ces fichiers.

Tout ce qui est écrit (questions, specs, tickets, fichiers du lot) est en français, dans le vocabulaire de `GLOSSARY.md`.

## Option `--reverse`

Le lot vient du reverse d'une application WinDev : `docs/reverse/resultat/lots/feature-<nom>.md`, rédigé par `reverse-windev`. Lis d'abord `.claude/references/reverse.md`, section `lots/feature-<nom>.md` : chaque point y porte ses `Sources :` (fiches du reverse), parfois **[déduit]** et une ligne `À trancher :`.

L'utilisateur ne connaît pas l'application d'origine : une question sur un lot du reverse ne lui apporte rien, il prendrait ta recommandation. Ce mode est donc **autonome** : tu décides toi-même ce qui est recommandable, et tu livres vite une première version complète. La QA la réajustera ensuite par des lots de retours. Tes décisions restent **traçables** : chacune s'écrit avec sa raison, pour qu'un retour puisse la retrouver et la défaire. Tu ne t'arrêtes que dans deux cas : un arrêt « Avant l'étape 1 », ou un lot déjà traité (étape 1, `etat.md` existant).

Les étapes restent les mêmes, avec ces différences :

- **Avant l'étape 1** : le lot doit être cadré, c'est-à-dire figurer dans la ligne `Lots cadrés` de `docs/reverse/resultat/cadrage.md`. Sinon, arrête-toi et indique de lancer `/cadrer-reverse` d'abord : les décisions transverses se prennent une fois pour tous les lots.
- **Avant l'étape 1, ordre des lots** : lis la ligne `Dépend de` du lot dans `docs/reverse/resultat/decoupage.md`. Ce sont ses **lots amont**. Chacun doit déjà avoir ses issues, c'est-à-dire un `docs/lots/<amont>/etat.md` avec des numéros de tickets. Sinon, arrête-toi et indique quel lot amont cadrer d'abord, dans l'ordre de la section « Ordre des lots » de `decoupage.md`. Les tickets de ce lot ont besoin des numéros de leurs bloqueurs amont (étape 5).
- **Étape 1** : le type est `feature` et le label celui de l'en-tête (`Label proposé`), repris tel quel. Le lot est **copié** vers `docs/lots/<label>/specs.md`, pas déplacé : le reverse garde son dossier résultat complet. Puis, dans `docs/reverse/resultat/etat.md`, complète la ligne du lot dans « Rédaction » par `→ transmis à frame-lot le <AAAA-MM-JJ>`. Les points sont déjà numérotés.
- **Étape 2** : pour chaque point, lis les sections de fiches citées dans ses `Sources :` (seulement elles, par `grep -n '^##'` puis `sed -n`), et pour la section `## Données`, les tables concernées dans `docs/reverse/resultat/modele-donnees.md`. La fonctionnalité n'existe pas encore dans le code : explore ce que le boilerplate offre déjà pour la porter (entités et features du core, `Folder`, champs génériques, tables, dialogs), c'est ce que la spec adaptera. Lis enfin, dans `docs/reverse/resultat/cadrage.md`, les sections dont la ligne `Lots` cite ce lot (`grep -n` sur son label), avec leurs ADR : ce sont des décisions acquises, comme les entrées du catalogue `.claude/references/correspondances-windev.md` qu'elles appliquent.
- **Étape 3 : décisions de l'agent**, à la place de la revue question par question. C'est ici que se décide ce que devient chaque comportement de l'original dans le système cible. Le reverse l'a décrit sans rien trancher (`reverse.md`, « Principe : description fidèle »). Tu ne poses aucune question : tu décides, dans cet ordre de priorité :
  1. une décision du cadrage ou une entrée du catalogue qui couvre le point s'applique telle quelle ;
  2. une question de `docs/reverse/resultat/questions.md` marquée `Réponse probable` donne la réponse, avec son lien ;
  3. sinon, reproduis l'existant, avec les moyens du boilerplate. L'objectif principal est de reproduire.

  Décide ainsi chaque ligne `À trancher`, chaque point **[déduit]**, chaque candidat à écarter, chaque point qui ne s'intègre pas tel quel dans le boilerplate (constaté à l'étape 2 : notion absente, design différent, comportement propre au client lourd) et chaque ligne `Anomalie` :
  - une anomalie est **reproduite**, sauf si le cadrage ou le catalogue la corrige, ou si la reproduire produit un résultat faux pour l'utilisateur (donnée perdue, déclaration erronée). Une anomalie reproduite passe telle quelle dans la spec et ses tickets, avec la mention « comportement d'origine, à reproduire », pour que l'agent d'`implement-lot` ne la corrige pas de lui-même ;
  - un candidat à écarter est écarté quand sa raison tient (obsolète, propre au client lourd, couvert par le catalogue), et va alors dans « Écartés » ;
  - un point **[déduit]** est pris dans son sens le plus probable, tel que le lot le décrit.

  Écris chaque décision sous son point dans `specs.md`, au format ci-dessous. La mention `(agent)` est la **trace** qu'un lot de retours cherchera.

  ```markdown
  > **Q :** <ce qu'il fallait trancher>
  > **R (agent) :** <ta décision> — <sa raison : cadrage, catalogue, réponse probable, reproduire, ou résultat faux évité>
  ```

  Une décision qui s'avère valoir pour d'autres lots (même notion, même motif WinDev) n'a pas été vue au cadrage : décide-la pour ce lot, et signale-la dans ton rapport final (voir **Fin**).
- **Étape 5** : chaque spec et chaque ticket portent une ligne `Sources reverse : <liens des fiches>`, reprise des points qu'ils couvrent. L'agent d'`implement-lot` y lira les règles exactes (messages, valeurs codées, formats). Chaque spec a aussi une section `## Points d'attention`, qui reprend **toutes** les anomalies de ses points, avec leur référence (`CLIENT_FICHE A-05`) et la décision de l'étape 3 :
  - `reproduite` : comportement d'origine, à reproduire tel quel ;
  - `corrigée` : comportement de l'original, puis comportement voulu dans la cible. L'écart est voulu : la fiche ne fait plus foi sur ce point.

  Chaque ticket reprend les points d'attention qui le concernent. Un parcours de recette qui touche une décision `(agent)` l'énonce dans son `Attendu`, pour que la QA la voie et la conteste.
- **Étape 6** : présente le récapitulatif sans attendre d'accord, puis enchaîne sur la publication. Tu juges seul la granularité, les arêtes et les coutures, selon les règles des étapes 4 et 5.
- **Fin** : ajoute au rapport le nombre de décisions `(agent)`, les anomalies corrigées avec leur raison, et les décisions transverses relevées à l'étape 3, chacune avec les lots qu'elle touche.

  Avant de proposer `/cadrer-reverse`, relis la ligne `Lots cadrés` de `docs/reverse/resultat/cadrage.md`. Le cadrage se lance normalement une fois, juste après `/reverse-windev` : la plupart des lots y figurent déjà. Propose `/cadrer-reverse <labels>` **seulement** pour les lots concernés absents de cette ligne, avec ces seuls labels. Si tous y figurent, ne propose aucune relance : la décision transverse reste signalée dans le rapport, et l'utilisateur juge s'il faut la reporter au cadrage.

  **Blocages amont** : un ticket qui s'appuie sur ce qu'un lot amont livre (entité, colonne, endpoint, composant, comme l'entité du dossier ou le champ Commune) est bloqué par le ticket amont qui le livre. Trouve ce ticket dans `docs/lots/<amont>/etat.md` (titres des tickets), et au besoin dans son corps (`gh issue view`). Si aucun ticket amont ne le livre seul, prends le dernier ticket de la spec amont qui le porte. Si le ticket amont est déjà fermé, n'ajoute pas l'arête. L'arête s'écrit `bloqué par #<n> (<lot amont>)` et s'ajoute aux arêtes internes au lot. Un ticket sans dépendance réelle sur l'amont n'en reçoit pas : il reste parallélisable.

## 1. Ranger le lot

- Détermine le type du lot : `retour` (retours de test sur l'existant) ou `feature` (features à construire). Déduis-le du nom ou du contenu du fichier ; s'il reste ambigu, demande-le.
- Établis le label (`lot.md`) : pour un retour, lis la date dans le nom du fichier passé en argument, sinon dans son contenu, et demande-la si elle reste introuvable ; pour une feature, propose un nom court tiré du titre du lot et fais-le valider.
- Si le fichier n'est pas déjà à `docs/lots/<label>/specs.md`, crée les dossiers manquants et déplace-le (`git mv` s'il est suivi, `mv` sinon).
- Un lot de features peut décrire une seule feature en texte libre : propose alors à l'utilisateur un découpage en points numérotés sous une section au nom de la feature, et écris-le dans `specs.md` une fois validé.
- Si `etat.md` existe déjà, le lot a été traité : demande à l'utilisateur ce qu'il veut faire avant d'aller plus loin.

Terminé quand le lot est à son chemin cible, en points numérotés.

## 2. Comprendre chaque point

Lis `docs/agents/domain.md`, `docs/agents/issue-tracker.md` et `docs/agents/triage-labels.md`, puis `GLOSSARY.md` et les ADR de `docs/adr/` qui touchent le lot. Pour chaque point, explore le code concerné jusqu'à savoir ce qui existe aujourd'hui et ce que le point change.

Pour un point qui touche l'UI, repère aussi comment l'application dessine déjà l'équivalent : tables, dialogs, sheets, formulaires. Le point suit ce design, il n'en invente pas un nouveau.

Repère enfin les points qui donnent lieu à une remontée boilerplate (définition dans `lot.md`).

Classe chaque point :

- **feature** : correction, évolution ou nouvelle fonctionnalité, dont le comportement attendu est connu ;
- **bug** : symptôme dont la cause reste à trouver (ex. « le dialog s'ouvre puis se referme »). Sa première étape sera un diagnostic.

Terminé quand chaque point du lot a un classement et une compréhension appuyée sur le code.

## 3. Revue question par question
<!-- Bientot remplacé par un grill-me plus soft que matt-pocock -->
Passe tous les points en revue, dans l'ordre du fichier. Pour chaque ambiguïté, chaque choix métier ou technique ouvert, chaque point « à confirmer », pose **une question à la fois**, avec ta recommandation et sa raison. Ce que tranchent déjà la mémoire, une ADR ou le glossaire est acquis : cite-le au lieu de le redemander. Un lot de features demande en général plus de questions qu'un lot de retours : le comportement attendu y est souvent à construire.

Écris chaque réponse dans `specs.md` dès qu'elle est donnée, sous le point concerné :

```markdown
> **Q :** <question>
> **R :** <réponse de l'utilisateur>
```

Un point que l'utilisateur écarte reçoit sa raison en réponse ; il ira dans la section « Écartés » de l'état.

Terminé quand chaque point non écarté se lit sans ambiguïté, réponses comprises.

## 4. Regrouper en specs

Tout point non écarté appartient à **exactement une spec**, même si cette spec ne donne qu'un ticket. Regroupe les points qui partagent une notion, y compris entre sections : « champs vides, pas de 0 » (`Global 1`, `Global 2`, `Folder 5`) forme une spec, et les renommages de libellés en forment une autre. Une spec est soit feature, soit bug, jamais les deux.

Une spec est implémentée par **un seul agent**, qui enchaîne ses tickets avec le même contexte. Elle reste donc à **5 tickets au plus** : au-delà, découpe-la en deux specs, la seconde bloquée par la première si elle en dépend. Deux specs sans blocage entre elles pourront être implémentées en parallèle.

Terminé quand la table point → spec couvre tout le lot.

## 5. Rédiger les brouillons

Rédige les brouillons dans ton scratchpad ; rien n'est publié avant l'étape 6.

- **Specs** : lis `~/.claude/plugins/marketplaces/mattpocock/skills/engineering/to-spec/SKILL.md` et suis son processus et son template, sections traduites en français. Ajoute en fin de spec une section `## Questions et réponses` qui reprend les échanges de l'étape 3 pour ses points, et une ligne `Points du lot : <Section> <n>, …`. La validation des coutures de test se fait dans le récapitulatif de l'étape 6.
- **Tickets** : lis `~/.claude/plugins/marketplaces/mattpocock/skills/engineering/to-tickets/SKILL.md` et découpe chaque spec selon ses règles (tracer bullets, arêtes de blocage, expand–contract pour les refactors larges), avec son template d'issue. Le corps commence par `## Spec` suivi de `#<spec>`. Une arête peut traverser deux specs. Une spec bug commence par un ticket `Diagnostic : <symptôme>`, à traiter avec `/diagnosing-bugs`, qui bloque les tickets de correction.
- **Recette** : pour chaque ticket, rédige 1 ou 2 parcours utilisateur qui prouvent que la correction ou la feature est livrée, au format de `lot.md`. Un ticket dont l'écran arrive avec un ticket ultérieur se recette sans interface (SQL, API ou commande, mode opératoire complet) : jamais de parcours sur un écran que ni lui ni ses bloqueurs ne livrent.
- **Remontées boilerplate** : pour chaque ticket repéré à l'étape 2, rédige la spec courte de ce que le boilerplate devra offrir, au format de `lot.md`, sans le métier du projet.

Chaque ticket rappelle les règles de code de `CLAUDE.md` qui le concernent :

- ticket UI : une ligne `Design existant : <écran ou chemin>` qui nomme ce qu'il doit suivre ;
- ticket qui donne lieu à une remontée : une ligne `Remontée boilerplate : voir docs/lots/boilerplate.md`.

Un point qui touche l'entité `Folder` (colonne, libellé, placeholder, valeur par défaut, formulaire du dossier) passe par le skill `update-folder` : lis `.claude/skills/update-folder/SKILL.md` pour que la spec exprime le changement en annotations de l'entité, et indique dans chaque ticket concerné que l'implémentation se fait avec `/update-folder`.

Si un chemin n'existe plus, retrouve le fichier avec `find ~/.claude/plugins -path '*to-spec/SKILL.md'` (idem pour `to-tickets`).

Terminé quand chaque spec a son brouillon et ses tickets avec leurs arêtes, chaque ticket ses parcours, et chaque ticket repéré sa remontée.

## 6. Récapitulatif global

Présente en une fois tout le lot :

- par spec : titre, type (feature/bug), points couverts, coutures de test envisagées ;
- sous chaque spec, ses tickets numérotés : titre, bloqué par (blocages amont compris, avec leur lot), ce qu'il livre, ses parcours de recette ;
- les remontées boilerplate ;
- les points écartés.

Demande si la granularité, les arêtes, les coutures, les parcours et les remontées conviennent, et s'il faut fusionner ou découper. Itère jusqu'à l'accord explicite de l'utilisateur.

## 7. Publier

Suis `docs/agents/issue-tracker.md` pour les commandes `gh`.

1. Crée le label du lot s'il manque (`gh label create`).
2. Publie chaque spec avec les labels du lot, `ready-for-agent` et `enhancement` (feature) ou `bug` (bug).
3. Publie les tickets dans l'ordre des dépendances, bloqueurs d'abord. Dans une spec, à dépendances égales, publie les tickets légers avant les lourds (migration, import, changement de schéma) : l'agent les traite dans l'ordre des numéros, et un ticket lourd fait grossir son contexte pour tous ceux qui le suivent. Publie-les avec le label du lot et `ready-for-agent` (plus `bug` pour ceux d'une spec bug), en remplaçant `#<spec>` par le numéro réel. Rattache chaque ticket à sa spec en sous-issue et pose chaque blocage en dépendance native (opérations de `docs/agents/issue-tracker.md`), y compris les blocages amont vers les tickets d'un autre lot ; remplis aussi sa section « Bloqué par » avec les numéros réels.

Terminé quand chaque spec et chaque ticket validés ont leur numéro d'issue, leur sous-issue et leurs dépendances.

## 8. Écrire les fichiers du lot

Avec les numéros d'issue réels, aux modèles de `lot.md` :

1. `etat.md` : chaque point du lot apparaît sous une spec ou dans les écartés, toutes les cases à ⬜.
2. `recette.md` : chaque ticket publié, hors diagnostic, a 1 ou 2 parcours.
3. `docs/lots/boilerplate.md` : chaque remontée validée est ajoutée en fin de fichier.

Terminé quand les trois fichiers sont écrits.

Avec `--observe`, lis ensuite `.claude/references/observateur.md` et suis-le pour `/frame-lot`, dans ta session et non en sous-agent : tu sais déjà ce qui s'est passé à chaque étape. Tu y écris le bilan de consommation du lancement dans `.claude/reports/optimisation/`, sans le commiter. Sans `--observe`, passe directement à la fin.

Termine par leurs liens, le nombre de specs et de tickets publiés, et le nombre de remontées ajoutées. Avec `--observe`, ajoute la ligne : `Consommation : <total éq.>, surtout <étape la plus coûteuse> · piste : <meilleure piste> ([bilan](<lien>))`.
