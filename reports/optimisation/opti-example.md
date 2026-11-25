# Consommation de reverse-windev : analyse — 2026-11-24

Commande `/reverse-windev analyse schemas/HONOR schemas/SALARIE schemas/INSEE --observe`. Trois fiches de tables écrites (toutes ❓, 10 questions au total), 11 conventions ajoutées ou complétées dans `conventions.md`, aucune ligne « À exporter » ajoutée. Lancement 10:05 UTC, rapport 10:14 UTC : **9 min**, sans interruption ni relance d'agent.

## Synthèse

| Agent | Modèle | Effort | Début (UTC) | Durée (min) | Requêtes | Contexte initial | Contexte max | Contexte moyen | Cache lu | Cache écrit | Sortie | Éq. | Part |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| session principale | opus-5-5 | medium | 10:05 | 6 | 21 | 43k | 83k | 69k | 1.39M | 63k | 11.5k | 275k | 16 % |
| Analyse table SALARIE [reverse-analyste] | opus-5-5 | medium | 10:06 | 3 | 18 | 31k | 104k | 77k | 1.30M | 86k | 21.5k | 346k | 20 % |
| Analyse table INSEE [reverse-analyste] | opus-5-5 | medium | 10:06 | 3 | 23 | 31k | 102k | 75k | 1.64M | 84k | 21.8k | 378k | 22 % |
| Analyse table HONOR [reverse-analyste] | opus-5-5 | medium | 10:06 | 4 | 45 | 32k | 138k | 91k | 3.99M | 120k | 31.0k | 704k | 41 % |
| **Total** | | | | | | | | | | | | **1704k** | |

**À retenir** : trois tables pour 1,70M éq., soit 476k éq. par table, contre 753k au lancement précédent (DOSSIER compris) et 550k sans lui. HONOR pèse 41 % : c'est la table la plus lue de l'application (15 lecteurs en code, 4 en PDF) et la seule avec des données réelles (612 rangées), donc un vrai travail plutôt qu'une perte.

## Coût par unité de travail

| Objet | Sources | Éq. | Éq. / rubrique | Requêtes | Contexte max | Remarque |
|---|---|---|---|---|---|---|
| schemas/HONOR | 22 rubriques (dont MONTANT[15]), 612 rangées, 19 lecteurs | 704k | 32k | 45 | 138k | 39 lectures ciblées : 11 anomalies, dont 2 chiffrées sur les données (seuil, doublons) |
| schemas/SALARIE | 72 rubriques, pas de données, 4 lecteurs | 346k | 5k | 18 | 104k | La plus sobre : peu de lecteurs, la table n'est que transportée |
| schemas/INSEE | 4 rubriques, pas de données, 12 lecteurs | 378k | 95k | 23 | 102k | Coût porté par les lecteurs (adresse, EDI, récupérations) |

Le constat du bilan précédent se confirme : une table coûte par ses lecteurs, pas par ses rubriques. SALARIE (72 rubriques, 4 lecteurs) coûte moins qu'INSEE (4 rubriques, 12 lecteurs).

## Étape par étape

### 1. Synchronisation — 10:05 → 10:06
Trois appels (`etat.md`, miroir disque, sources plus récentes que les fiches) et deux recherches de lecteurs, sans aucun problème de sources à trancher.
**Justifié** : la recherche des lecteurs (nom et alias, `code-brut.md` puis texte des PDF) a pris 2 appels pour les trois tables.
**Améliorable** : le contexte d'entrée de l'orchestrateur est de 43k, dont `reverse.md` et `etat.md` lus en entier (17k car.) : c'est le socle normal d'un lancement.

### 2. Analyse table SALARIE — 10:06 → 10:09
18 requêtes, 11 lectures, aucune erreur ; la fiche confirme qu'aucun écran ne saisit la table.
**Justifié** : tout.
**Améliorable** : une sortie de 32k car. relue depuis `tool-results/` (sortie trop longue persistée, puis relue en entier), sans doute la lecture groupée des tables voisines par `xlsx.sh`.

### 3. Analyse table INSEE — 10:06 → 10:09
23 requêtes, recherche dans tous les PDF par `pdftotext | grep`, sans `Read` de PDF.
**Justifié** : la recherche dans les PDF a corrigé la liste des lecteurs de l'orchestrateur (BENEF_FEN ne lit pas INSEE ; SELCP lit INSEE sans que le grep l'ait relevée).
**Améliorable** : rien de chiffrable.

### 4. Analyse table HONOR — 10:06 → 10:10
45 requêtes, 39 lectures pour 116k car., contexte jusqu'à 138k.
**Justifié** : 19 lecteurs à parcourir et un export de 612 rangées, extrait vers le scratchpad puis interrogé.
**Améliorable** : 39 lectures pour 19 lecteurs, soit deux passes par lecteur en moyenne. Regrouper plusieurs `grep -n` dans un même appel réduirait les requêtes : chaque requête rejoue ~91k de contexte (9k éq.).

### 5. Reports et rapport — 10:09 → 10:14
Comptes rendus reportés par `Edit` dans `etat.md` et `conventions.md`, sans relance d'agent ni convention contradictoire.
**Justifié** : tout.

## Suivi des pistes
| Piste du bilan précédent | Appliquée ? | Effet mesuré |
|---|---|---|
| 1. Lire les PDF des autres objets par `pdftotext` + `grep`, jamais `Read` | Oui (`reverse-analyste.md`) | Aucun `Read` de PDF ; contexte max ≤ 138k contre 218k pour DOSSIER ; éq. moyen par table de 753k à 476k |
| 2. Rappeler l'absence de Python | Oui | 0 appel en erreur, contre 4 + 1 tentative `python3` |
| 3. Passer à l'analyste la liste des lecteurs d'une table | Oui (`SKILL.md` §2) | Les analystes sont partis de la liste ; INSEE l'a corrigée (1 faux positif, 1 oubli) |

## Pistes
| # | Piste | Gain estimé | Effort |
|---|---|---|---|
| 1 | `SKILL.md` §2 : chercher aussi les lecteurs par le nom de la fenêtre qui gère la table (SELCP pour INSEE), et ne garder un lecteur PDF que si l'alias apparaît comme `ALIAS.` ou dans un appel `XTB("<NOM>"` | 1–2 recherches par table chez l'analyste, ~20k éq. par table | Une phrase |
| 2 | `.claude/agents/reverse-analyste.md` : regrouper les `grep -n` sur plusieurs lecteurs dans un seul appel, plutôt qu'un appel par lecteur | Sur HONOR, ~15 requêtes × 9k = ~130k éq. ; sur les tables et classes à nombreux lecteurs restantes, du même ordre | Une phrase |
| 3 | Surveiller `conventions.md` : 12,8k car. contre 5,1k au dernier commit, lu par chaque analyste. Au-delà de ~20k, le scinder en un index de conventions par thème (adresses, EDI, échange) | Sur ~50 objets restants, 2k tokens de moins par requête × ~25 requêtes × 0,1 = ~5k éq. par objet, ~250k sur le reverse | Moyen, plus tard |

## Ce qu'il ne faut pas changer
- Trois analystes en parallèle : 9 min pour trois tables, sans contention ni limite d'usage.
- Liste des lecteurs fournie par l'orchestrateur : 2 appels côté orchestrateur, et les analystes n'ont plus de recherche à refaire.
- Analyste en Opus : les fiches ont relevé des anomalies chiffrées sur les données (seuil appliqué différemment en EDI et sur papier, lignes en double), qui pèseront dans les lots.
