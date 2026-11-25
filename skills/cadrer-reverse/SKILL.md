---
name: cadrer-reverse
argument-hint: "[feature-<nom> …] [--observe]"
description: Tranche, une fois par application, les décisions transverses du reverse (notions partagées entre lots, motifs WinDev) avant frame-lot --reverse, et les écrit dans le cadrage, les ADR et le catalogue de correspondances.
model: opus
effort: high
disable-model-invocation: true
metadata:
  version: 1.0.0
---

# Cadrage de l'intégration

Le cadrage se place entre `/reverse-windev`, qui décrit l'original sans rien décider, et `/frame-lot --reverse`, qui décide lot par lot. Il tranche une seule fois les décisions **transverses** :

- une **notion partagée** : une notion portée par plusieurs lots (une même structure d'adresse, une table lue par plusieurs fonctionnalités, le dossier face au `Folder` du boilerplate) ;
- un **motif** : un comportement qui tient au client lourd WinDev ou à HFSQL plutôt qu'au métier, et que toute application WinDev reprise dans le boilerplate rencontrera.

Une question qui ne touche qu'un lot reste à `frame-lot`. Le cadrage la laisse passer.

Lis d'abord, dans `.claude/references/reverse.md`, les sections « Principe : description fidèle » et `cadrage.md`, puis le **catalogue** `.claude/references/correspondances-windev.md` : ses règles s'appliquent d'office. Lis ensuite `docs/agents/domain.md`, `GLOSSARY.md` et les ADR de `docs/adr/`.

Tout ce qui est écrit est en français, dans le vocabulaire de `GLOSSARY.md`.

## 1. Fixer le périmètre

Le périmètre est l'ensemble des lots de `docs/reverse/resultat/lots/` que le cadrage n'a pas encore couverts, c'est-à-dire ceux absents de la ligne `Lots cadrés` de `docs/reverse/resultat/cadrage.md` (tous les lots si le fichier n'existe pas). Des labels passés en argument le remplacent. `--observe` ajoute le bilan de consommation en fin de lancement (section 6).

Lis la phase et la section « Rédaction » de `docs/reverse/resultat/etat.md`. Un lot à ⬜ ou 🔄 n'est pas rédigé : liste-les et demande s'il faut cadrer sans eux (ils seront cadrés à un lancement suivant) ou attendre la fin de la rédaction. Un cadrage partiel manque les notions que partagent les lots absents.

Un cadrage existant est acquis : ses décisions s'appliquent aux nouveaux lots, sans question.

Terminé quand le périmètre est la liste des lots à cadrer, validée si des lots manquent.

## 2. Connaître le socle

Lis `docs/reverse/resultat/README.md`, `decoupage.md` et `modele-donnees.md` : ils donnent les fonctionnalités, leurs dépendances et les tables partagées.

Lance un sous-agent `Explore` (largeur « medium »), description `Inventaire du boilerplate`, qui lit `src/backend/CLAUDE.md` et `src/frontend/AGENTS.md`, puis rend l'**inventaire** du core : pour chaque notion du core (entités, `Folder`, champs génériques, utilisateurs et authentification, navigation et menus, tables, dialogs, imports, génération de PDF), ce qu'elle offre et son chemin, en une ligne.

Terminé quand tu as l'inventaire du core.

## 3. Repérer les questions transverses

Les lots pèsent ensemble plusieurs centaines de Ko : tu ne les lis pas toi-même. Lance un sous-agent `general-purpose` par lot du périmètre, quatre au plus en même temps, en arrière-plan, description `Repérage <label>`, avec ce prompt :

```
Lis le lot docs/reverse/resultat/lots/<label>.md et le catalogue .claude/references/correspondances-windev.md. Ne lis aucun autre fichier. Relève dans le lot :
- [motif] un comportement qui tient au client lourd WinDev ou à HFSQL plutôt qu'au métier : session et contexte courant, menus grisés ou cachés, fenêtres modales de sélection, chaînes complétées d'espaces, contrôles portés par l'écran seul, constantes figées dans le programme, secrets en clair, utilitaires de base (réorganisation, sauvegarde, purge), fichier d'échange, impression sur fond de formulaire, données conservées sans écran. Indique l'entrée du catalogue qui le couvre, ou « absent ».
- [partagé] une notion que le lot partage avec un autre lot : il cite un autre lot, reprend une structure décrite ailleurs, ou lit une table d'une autre fonctionnalité.
Une règle métier propre au lot ne se relève pas. Rends seulement cette liste, une ligne par élément, sans phrase autour :
## Repérage <label>
- [motif] <motif> — <Section n>, … — catalogue : <titre de l'entrée> | absent
- [partagé] <notion> — <Section n>, … — autres lots : <labels>
```

Fusionne les comptes rendus par notion. Une notion est **retenue** si c'est un motif, ou si elle est partagée par au moins deux lots, cadrés ou non. Puis donne un statut à chaque notion retenue :

- **acquise** : couverte par une entrée du catalogue, une décision de `cadrage.md` ou une ADR. Elle s'applique sans question ;
- **à trancher** : sinon. Lis alors les points qu'elle cite, par `grep -n` puis `sed -n` dans les lots, et seulement eux, avec les sections de fiches de leurs `Sources :` quand le comportement de l'original reste flou.

Range les notions à trancher en mettant les structurantes en premier (modèle de données, contexte de travail, navigation), puis les motifs techniques : les décisions suivantes en dépendent.

Terminé quand chaque notion retenue a ses lots, ses points et son statut, et chaque notion à trancher sa lecture des points.

## 4. Revue question par question

Présente d'abord en une fois la liste ordonnée : les notions à trancher, puis les notions acquises avec la règle qui s'applique. L'utilisateur peut contester une notion acquise : elle devient une question, et sa décision une **exception** pour cette application.

Pose ensuite **une question à la fois**, dans l'ordre. Chaque question donne les points concernés, le comportement de l'original, ce que l'inventaire du core offre déjà, et ta recommandation avec sa raison. Ta recommandation par défaut : reproduire ce que l'utilisateur voit et obtient, avec les moyens du boilerplate. Un mécanisme propre au client lourd s'adapte, le comportement métier qu'il sert se garde.

Pour un motif, demande aussi sa **portée** : `catalogue` si la décision vaut pour toute application WinDev (ta recommandation quand elle ne dépend pas du métier), `application` sinon.

Écris chaque réponse dans `cadrage.md` dès qu'elle est donnée, au modèle de `reverse.md`.

Terminé quand chaque notion retenue a sa section dans `cadrage.md`, décision et portée comprises.

## 5. Écrire les décisions

1. **ADR** : invoque le skill `mattpocock-skills:domain-modeling` pour le format et ses trois critères. Une décision qui les remplit tous (difficile à défaire, surprenante sans contexte, fruit d'un vrai compromis) devient une ADR, avec une ligne `Lots : <labels>`. Sa section de `cadrage.md` porte son lien.
2. **Glossaire** : chaque terme tranché pendant la revue entre dans `GLOSSARY.md`, toujours au format de `domain-modeling`.
3. **Catalogue** : chaque décision de portée `catalogue` y devient une entrée, au modèle donné en tête du fichier, sans le métier de l'application, dont le nom n'apparaît que dans `Vu dans`. Ajoute aussi sa remontée en fin de `docs/lots/boilerplate.md`, de type `correspondance` (`.claude/references/lot.md`) : le catalogue de référence vit dans `api_comtat_boilerplate`.
4. **Suivi** : dans `cadrage.md`, ajoute les lots du périmètre à la ligne `Lots cadrés`. Dans `docs/reverse/resultat/etat.md`, écris ou mets à jour la section « Cadrage » (`reverse.md`).

Terminé quand chaque décision est à sa place, chaque entrée nouvelle du catalogue a sa remontée, et les lots du périmètre sont dans `Lots cadrés`.

## 6. Rapport

Ne commite rien : l'utilisateur décide quand versionner.

Avec `--observe`, lis `.claude/references/observateur.md` et suis-le pour `/cadrer-reverse`, dans ta session et non en sous-agent : tu sais déjà ce qui s'est passé à chaque étape. Tu y écris le bilan de consommation du lancement dans `.claude/reports/optimisation/`, sans le commiter. Sans `--observe`, passe directement au rapport.

```markdown
## Cadrage eddas2

Lots cadrés : <n>/<total> · Notions : <n> tranchées, <n> acquises · ADR : <n> · Catalogue : <n> entrées ajoutées, <n> exceptions
Consommation (avec `--observe`) : <total éq.>, surtout <étape ou lot le plus coûteux> · piste : <meilleure piste> ([bilan](<lien>))

### 🧭 Décisions
- <notion> → <décision en une ligne> (<portée>, [ADR-nnnn](<lien>))

### ▶️ Suite
- /frame-lot docs/reverse/resultat/lots/<lot>.md --reverse
```

« Suite » donne les lots cadrés dans l'ordre de `decoupage.md`, un par ligne. Les lots non rédigés au moment du cadrage y figurent avec `/cadrer-reverse <label>`.
