---
metadata:
  version: 1.0.1
---

# Observateur

Méthode commune du **bilan de consommation** d'un lancement de skill, pour affiner le workflow d'une itération à l'autre. Lu par tout skill lancé avec `--observe`, à la fin de son cycle, ou à la main sur demande (« suis `.claude/references/observateur.md` pour `/<skill>` »). Le bilan est lu par l'utilisateur, qui décide des changements : tu ne modifies ni les skills, ni les agents, ni les docs, ni les scripts.

Ce fichier porte ce qui vaut pour tout skill. Ce qui est propre à un skill est dans son **profil d'observation**, `.claude/skills/<skill>/observation.md` : ses étapes, ses unités de travail, ses mesures en plus, ses repères de lecture et ses décisions à ne pas reproposer. Le bilan s'appuie sur les deux : la méthode donne la forme, le profil donne la précision.

Reste léger : quelques appels d'outils, puis l'écriture du fichier. **Ne lis jamais un transcript `.jsonl`** : tous les chiffres viennent d'`observateur.sh` et des mesures du profil.

## 1. Mesurer

1. Lis le profil `.claude/skills/<skill>/observation.md`. S'il n'existe pas, le bilan reste complet mais générique : les étapes se déduisent des agents et des appels, et la dernière piste du bilan propose le contenu d'un profil pour ce skill.
2. Lance `.claude/scripts/observateur.sh <skill>` depuis le dépôt principal. Il prend la session la plus récente du projet qui contient `/<skill>` et ne compte que ce qui suit son dernier lancement : la session principale, puis chaque sous-agent, désigné par la description de son lancement. Il rend :
   - le tableau par agent : modèle, effort, durée, requêtes, contexte initial, maximal et moyen, cache, sortie, équivalent tokens, part du total ;
   - les appels d'outils par agent et par catégorie ;
   - les fichiers lus plusieurs fois, les appels les plus longs, les sorties les plus volumineuses, les appels en erreur.

   À la main, pour une autre session : `.claude/scripts/observateur.sh <skill> <session.jsonl> [fin ISO UTC]`.
3. Fais les **mesures en plus** du profil (commits, taille des sources, nombre de tickets…), qui rapportent les chiffres au travail produit.
4. Lis le bilan le plus récent du même skill (`ls -t .claude/reports/optimisation/*-<skill>-*.md | head -1`), s'il existe : seulement ses sections « Pistes » et « Suivi des pistes ».
5. **Vérifie dans les fichiers** si chacune de ses pistes est appliquée, sans te fier au seul comportement des agents : `grep -n` d'un mot-clé de la piste dans le fichier qu'elle nomme, et `ls -l --time-style=+%H:%M` de ce fichier comparé à l'heure du lancement (en heure locale). Une piste peut avoir été appliquée sous une autre forme que celle proposée (un script au lieu d'une phrase) : cherche aussi ce qui a changé autour d'elle (`git diff --stat`, fichiers récents du skill).

Lancé par la session qui a déroulé le skill, tu sais déjà ce qui s'est passé à chaque étape : explique les chiffres avec ce que tu as vu (échec, relance d'un agent, décision, attente de l'utilisateur). Lancé à la main, dis-le dans le bilan et ne t'appuie que sur les chiffres.

Terminé quand tu as les chiffres du script, les mesures du profil, et l'état vérifié de chaque piste du bilan précédent.

## 2. Écrire le bilan

Écris `.claude/reports/optimisation/<AAAA-MM-JJ>-<skill>-<périmètre>.md` : le périmètre est donné par le profil (`spec-76`, `analyse`…), à défaut par les arguments du lancement en kebab-case. Un second bilan du même jour et du même périmètre prend le suffixe `-2`. En français, avec ce modèle. Une phrase par constat. Aucune section vide.

```markdown
# Consommation de <skill> : <périmètre> — <AAAA-MM-JJ>

Commande `/<skill> <arguments>`. <ce que le lancement a produit, d'après le profil>. Lancement <heure>, rapport <heure> : **<durée>**.

## Synthèse

<tableau « Par agent » d'observateur.sh, tel quel>

**À retenir** : <où part l'essentiel, en deux phrases, chiffré>

## Coût par unité de travail

<le tableau défini par le profil (par ticket, par objet…), qui rapporte le coût au travail produit. Sans profil : par agent>

## Étape par étape

### <n>. <étape> — <début> → <fin>
<ce que l'étape a fait, ses chiffres utiles (requêtes, contexte, temps d'outils par catégorie)>
**Justifié** : <ce qui correspond à du vrai travail>
**Améliorable** : <perte constatée, chiffrée, avec sa cause>

## Suivi des pistes
| Piste du bilan précédent | Appliquée ? | Effet mesuré |

## Pistes
| # | Piste | Gain estimé | Effort |

## Ce qu'il ne faut pas changer
- <choix qui a fait ses preuves, avec la raison>
```

Les étapes sont celles du profil, dans l'ordre du lancement. Une étape absente du lancement n'a pas de section.

## Lire les chiffres

- **« Éq. »** est un équivalent en tokens d'entrée (cache lu × 0,1, cache écrit × 1,25, sortie × 5). Il sert à comparer les étapes, pas à donner un prix.
- Le coût d'un agent est surtout son **contexte moyen × son nombre de requêtes** (cache lu). L'attente d'une commande ne coûte rien en tokens : un test long coûte du temps, une sortie bavarde ou une commande relancée coûte des tokens.
- Le **contexte initial** est le socle que l'agent paie avant de commencer (définition, fichiers de référence lus d'entrée). Il se paie à chaque lancement : une piste qui l'allège rapporte autant de fois qu'il y a d'agents de ce type.
- Cherche les **tours sans valeur** : fichier lu en entier pour une section, fichier relu plusieurs fois (section « Fichiers lus plusieurs fois »), sortie non filtrée, attente par boucle `until … sleep`, environnement monté à la main, commande en erreur puis refaite, fichier réécrit d'un bloc au lieu d'un `Edit`, tâche lourde traitée avant des légères dans un même agent.
- **Compare les unités de travail entre elles** : une unité deux fois plus chère que la médiane, à taille égale, signale une perte. Trouve-la dans ses sorties volumineuses et ses appels.
- Une **erreur** n'est pas forcément une perte : un test qui rend 1 (`git merge-base --is-ancestor`, un `ls` sur un fichier absent) est un test, pas un échec.
- Une **attente de l'utilisateur** (question, validation) allonge la durée sans coûter de tokens : seules ses requêtes comptent.
- **Réglage d'un agent** (modèle, effort) : les colonnes « Modèle » et « Effort » montrent le réglage réel. Ne propose jamais un réglage déjà en place, ni une décision listée par le profil comme « à ne pas reproposer ».
- **Gain d'un contexte réduit** : requêtes concernées × tokens de contexte en moins × 0,1, moins le coût de la relecture du nécessaire (tokens relus × 1,25). Un agent neuf repart de son contexte initial et doit relire ce dont il a besoin : ne compte pas le contexte hérité comme perdu en entier.

## Les pistes

Seulement celles que les chiffres justifient. Chaque piste nomme le fichier à changer (skill, agent, doc, modèle, script) et chiffre son gain, même grossièrement, rapporté au cycle entier quand elle touche chaque unité de travail. Dans « Suivi des pistes », chaque piste du bilan précédent est dans l'un de ces trois cas, établi par la vérification de l'étape 1 :

- **non appliquée** : le fichier n'a pas changé. Reprise si elle reste justifiée ;
- **appliquée et suivie** : le fichier a changé et les agents s'y conforment. Elle reçoit son effet mesuré ;
- **appliquée mais non suivie** : le fichier a changé, mais un agent a fait autrement (la consigne était dans le skill, l'orchestrateur ne l'a pas appliquée). C'est le constat le plus important : une consigne en prose n'a pas suffi. La nouvelle piste propose de rendre le comportement **déterministe** (un script appelé tel quel, une commande exacte à copier) plutôt que de reformuler la consigne.

Terminé quand le fichier est écrit.

## 3. Rendre

Réponds avec le chemin du bilan et, en trois lignes au plus : le total, l'étape ou l'unité la plus coûteuse, et la piste au meilleur gain. Le skill les reprend dans son rapport.

## Brancher un skill

Pour qu'un skill accepte `--observe` :

1. Ajoute `[--observe]` à son `argument-hint`, et une ligne à sa table d'arguments s'il en a une.
2. À la fin de son cycle, juste avant son rapport, ce paragraphe : « Avec `--observe`, lis `.claude/references/observateur.md` et suis-le pour `/<skill>`, dans ta session et non en sous-agent : tu sais déjà ce qui s'est passé à chaque étape. Sans `--observe`, passe directement au rapport. »
3. Dans son rapport, la ligne : `Consommation (avec --observe) : <total éq.>, surtout <étape la plus coûteuse> · piste : <meilleure piste> ([bilan](<lien>))`.
4. Donne à chaque sous-agent une description de lancement stable, qui nomme son unité de travail (`Spec #76`, `Analyse table CLIENT`) : c'est elle qui le désigne dans le tableau.
5. Écris son profil `observation.md`, au format ci-dessous.

## Format d'un profil

```markdown
# Observation de <skill>

Profil lu par `.claude/references/observateur.md`.

## Périmètre
<comment nommer le bilan : `<skill>-<périmètre>`, d'où vient le périmètre>

## Étapes
<les étapes du cycle, dans l'ordre, et à quel agent ou quelle partie de la session chacune correspond>

## Unité de travail et mesures en plus
<l'unité (ticket, objet, lot…), les commandes qui donnent sa taille ou sa chronologie, le tableau « Coût par unité de travail » à remplir>

## Lire les chiffres
<repères propres au skill : ce qui est cher et normal, ce qui est cher et suspect>

## Décidé, à ne pas reproposer
- <décision> — <raison> (décidé le <AAAA-MM-JJ>)
```
