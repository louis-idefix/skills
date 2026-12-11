# Commandes des skills

Pense-bête : quelle commande taper pour quelle action. Le déroulé complet est dans [workflow.md](workflow.md).

## /frame-lot : cadrer un lot

| Je veux… | Commande |
|---|---|
| Transformer un lot de retours en specs et tickets | `/frame-lot docs/lots/retour-2026-11-19/specs.md` |
| Partir d'un fichier rangé ailleurs (il sera déplacé dans `docs/lots/<label>/`) | `/frame-lot chemin/vers/retours-2026-11-19.md` |
| Cadrer une feature décrite en texte libre | `/frame-lot chemin/vers/generation-pdf.md` |

Pour un retour, la date du lot se lit dans le nom du fichier. Pour une feature, le skill propose un label `feature-<nom>` et te le fait valider.

## /implement-lot : implémenter un lot

| Je veux… | Commande |
|---|---|
| Choisir parmi les lots qui ont des tickets ouverts | `/implement-lot` |
| Traiter tout un lot | `/implement-lot docs/lots/retour-2026-11-19` |
| Traiter un seul ticket | `/implement-lot #88` |
| Traiter plusieurs tickets | `/implement-lot #88 #89` |
| Traiter une plage de tickets | `/implement-lot #86-#95` |
| Traiter tous les tickets d'une spec | `/implement-lot #70` |
| Traiter une spec sans lot (clonée, écrite à la main) | `/implement-lot #141` : propose un lot express et demande confirmation. Spec trop grosse : renvoie vers `/frame-lot` |
| Idem, sans confirmation | `/implement-lot #141 --express` |
| Relancer un ticket ❓ après avoir répondu | répondre en commentaire sur le ticket, retirer `needs-info`, puis relancer la même commande |
| Ajouter le bilan de consommation en fin de cycle | ajouter `--observe`, ex. `/implement-lot #70 --observe` |

Fais `/clear` avant chaque lancement : l'orchestrateur garderait sinon tout le contexte du lancement précédent. Le lot se déduit du label du ticket. Seuls les tickets ouverts, sans bloqueur ouvert et sans `needs-info` sont lancés. Les autres restent en attente et apparaissent dans le rapport. Lance la commande depuis la branche de travail (`dev`), jamais depuis `main` ou `preprod`.

## /update-folder : propager l'entité Folder

| Je veux… | Commande |
|---|---|
| Réaligner le DTO, le service et le formulaire après une modification de `folder.entity.ts` | `/update-folder` |

## Observateur : mesurer un lancement

| Je veux… | Commande |
|---|---|
| Le bilan de consommation en fin de cycle | ajouter `--observe` à n'importe quel skill : `/frame-lot <lot> --observe`, `/implement-lot #70 --observe`, `/reverse-windev analyse --observe`, `/update-folder --observe` |
| Le bilan d'un lancement oublié | demander : « suis `.claude/references/observateur.md` pour `/<skill>` » |
| Le bilan d'une autre session | même phrase, avec le transcript et l'heure de fin (`~/.claude/projects/<projet>/<session>.jsonl 2026-11-20T15:09:30Z`) |
| Les chiffres bruts seulement | `.claude/scripts/observateur.sh <skill> [session.jsonl] [fin]` |
| Brancher `--observe` sur un autre skill | suivre « Brancher un skill » dans [observateur.md](../references/observateur.md) |

La méthode est commune ([observateur.md](../references/observateur.md)) ; ce qui est propre à un skill (étapes, unité de travail, décisions à ne pas reproposer) est dans son profil `.claude/skills/<skill>/observation.md`. Les bilans vont dans `.claude/reports/optimisation/`.

## Scripts

| Je veux… | Commande |
|---|---|
| Lancer toute la suite (front, back, e2e) | `.claude/scripts/tests.sh` |
| Lancer une partie, ou des fichiers précis | `.claude/scripts/tests.sh front features/core/folders` |
| Lire un classeur xlsx | `.claude/scripts/xlsx.sh docs/imports/import-dossiers-essai.xlsx` |
