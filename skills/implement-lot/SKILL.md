---
name: implement-lot
argument-hint: "[#n | #n #m | #n-#m | #spec | docs/lots/<label>] [--express] [--observe]"
description: Implémente les specs d'un lot, un sous-agent neuf par spec, en suivant la frontière des dépendances, et tient à jour etat.md, recette.md et boilerplate.md.
model: opus
effort: medium
disable-model-invocation: true
metadata:
  version: 3.2.0
---

# Implémenter un lot

Tu es l'**orchestrateur**. Tu n'implémentes aucun ticket toi-même : chaque spec est confiée à un sous-agent `spec-implementer`, lancé neuf, dans son propre worktree, qui enchaîne ses tickets. Toi, tu calcules la **frontière**, tu lances les sous-agents, tu fusionnes leur travail sur la **branche d'intégration** et tu tiens à jour les fichiers du lot.

Lis d'abord `.claude/references/lot.md` : modèles des fichiers du lot et qui les écrit. Tu es le seul à écrire `etat.md`, `recette.md` et `boilerplate.md`.

Arguments : les specs ou tickets à traiter (`#70`, `#86-#95`, `#86 #91`), ou le chemin du lot (son dossier ou son `etat.md`) pour le traiter en entier. Le lot se déduit du ticket : son label `retour-*` ou `feature-*` nomme le dossier `docs/lots/<label>/`. Une spec désigne tous ses tickets ; un ticket seul est traité par l'agent de sa spec, limité aux tickets demandés. Une spec sans lot reçoit un **lot express** (section 1). Sans argument, liste les lots de `docs/lots/` qui ont des tickets ouverts et demande lequel traiter. `--express` crée le lot express sans demander de confirmation. `--observe` ajoute le bilan de consommation en fin de cycle (section 4).

## 1. Préparer

**Spec sans lot.** Si la spec demandée, ou la spec parente du ticket demandé, n'appartient à aucun lot, crée un lot express en suivant la section « Lot express » de `lot.md`. Ne lis que la spec et la liste de ses sous-tickets ; le code reste aux sous-agents.

- **Elle tient en un lot express** : sans `--express`, demande une confirmation en une seule question. Elle indique le label proposé, les tickets (ou « la spec est son propre ticket ») et les parcours de recette prévus. Avec `--express`, enchaîne sans demander. Passe ensuite directement aux points 3 à 5 : le label ne se crée et les fichiers ne s'écrivent qu'au point 6, une fois la branche de départ vérifiée et le worktree d'intégration ouvert.
- **Elle est trop grosse** : arrête-toi sans rien écrire, et donne la raison et les commandes `frame-lot` de `lot.md`. `--express` ne contourne pas cet arrêt.

1. Lis l'en-tête d'`etat.md` et les seules lignes de specs et de tickets, sans les remarques : `grep -nE '^(Label|### #|- (⬜|✅|❓) #)' etat.md`. Le label du lot est dans l'en-tête.
2. Liste les tickets du lot sur GitHub (label du lot), avec leur état, leurs labels, leur spec et `issue_dependencies_summary` (`docs/agents/issue-tracker.md`). Le **périmètre** : tickets ouverts, à ⬜ ou ❓ dans `etat.md` (un ❓ dont l'utilisateur a retiré `needs-info` a reçu sa réponse en commentaire), dans la plage demandée, regroupés par spec.
3. Vérifie la **branche de départ**, celle du checkout de l'utilisateur au lancement : le lot y sera fusionné à la fin (section 4).
4. Prépare la branche d'intégration `lot/<label>` :
   - **elle n'existe pas** : crée-la depuis la branche de départ et retiens celle-ci par `git config branch.lot/<label>.depart <branche de départ>`.
   - **elle existe** : la branche de départ doit être la sienne. C'est le cas si elle vaut `branch.lot/<label>.depart`, ou, sans cette clé, si `lot/<label>` est déjà contenue dans la branche de départ (`git merge-base --is-ancestor lot/<label> HEAD`). Dans ce cas, enregistre la clé. Rebase ensuite `lot/<label>` sur la branche de départ dans le worktree d'intégration, pour partir d'une base à jour. En cas de conflit, `git rebase --abort` et arrête-toi en le signalant.
5. Ouvre un worktree dédié à la branche d'intégration, à côté du dépôt (`git worktree add ../<dépôt>-<label> lot/<label>`), s'il n'existe pas encore. Les fusions s'y font et le checkout de l'utilisateur reste intact. Si ce checkout a des modifications non commitées, signale-les : elles ne seront pas dans la branche d'intégration.
6. **Lot express** : crée et pose le label sur GitHub, écris `docs/lots/<label>/etat.md` et `recette.md` dans le worktree d'intégration, puis commite-les en un seul commit `docs(lot): lot express #<spec>`. Fais ensuite les points 1 et 2 sur ce lot.

**Blocage.** Ne démarre pas si la branche de départ est `main` ou `preprod`, branches de production, ni si la branche d'intégration existe et que la branche de départ n'est pas la sienne. N'écris rien, ne lance aucun sous-agent. Explique à l'utilisateur pourquoi tu bloques et ce qu'il doit faire :

- sur `main` ou `preprod` : `git switch dev` (ou la branche de travail du lot), puis relancer le skill ;
- sur une autre branche que celle du lot : nommer la branche de départ du lot (`git config branch.lot/<label>.depart`, ou la branche qui contient `lot/<label>`), demander de basculer dessus, puis relancer le skill. Si l'utilisateur veut vraiment changer la branche de départ, il met la clé à jour lui-même.

Terminé quand la branche d'intégration est à jour sur la branche de départ, qu'elle a son worktree et que le périmètre est listé par spec.

## 2. Boucle de frontière

La **frontière** : specs du périmètre qui ont encore des tickets à traiter, dont aucun ticket n'est bloqué par un ticket ouvert d'une **autre** spec (de ce lot ou d'un lot amont), et qu'aucun sous-agent ne traite déjà. Les blocages entre tickets d'une même spec sont l'affaire de son agent. Un ticket `needs-info` sort du périmètre, avec les tickets qu'il bloque.

1. Lance un sous-agent `spec-implementer` par spec de la frontière, trois au plus en même temps, en arrière-plan, avec `isolation: "worktree"`. Le prompt ne contient que des pointeurs : numéro de la spec, tickets à traiter, branche d'intégration, chemin du lot. La spec, ses tickets et `etat.md` portent tout le reste, dont les tests rouges hors spec déjà connus.
2. À chaque compte rendu, dans le worktree d'intégration :
   - fusionne la branche en avance rapide : `git merge --ff-only spec-<n>`. Si une autre spec est passée entre-temps, demande au même sous-agent (`SendMessage`) de rebaser sur la pointe de la branche d'intégration et de relancer ses tests, puis réessaie ;
   - reporte le compte rendu dans les fichiers du lot (point 3) et commite-les en un seul commit `docs(lot): spec #<n>` ;
   - une fois ce commit fait, dans une commande séparée, ferme chaque ticket **fait** avec un commentaire qui cite son commit ;
   - **diagnostic** : commente la cause sur le ticket de correction, ferme le diagnostic ;
   - **bloqué** : commente sa question sur le ticket, remplace `ready-for-agent` par `needs-info`.
3. Reporte le compte rendu dans les fichiers du lot. Avant chaque `Edit`, lis la zone à modifier par `Read` avec `offset` et `limit`, le numéro de ligne venant d'un `grep -n` : l'outil refuse un fichier non lu, et le lire en entier est inutile. Modifie les fichiers du lot par `Edit` seulement : il n'y a pas de Python sur la machine, et un script `sed` sur du texte multiligne est fragile.
   - chaque ticket à ✅ (fait, diagnostic) ou ❓ (bloqué, question en dessous) dans `etat.md` ;
   - remarques → sous le ticket dans `etat.md` ;
   - écart avec la remontée → remarque d'implémentation sous l'entrée du ticket dans `boilerplate.md`. Pour un ticket de lot express qui touche le core sans avoir d'entrée, ajoute-la en fin de fichier, au modèle de `lot.md` ;
   - écart avec la recette → ajuste les parcours du ticket dans `recette.md` pour qu'ils décrivent ce qui est livré, et note-le en remarque dans `etat.md`. Un parcours qui demande un écran pas encore livré passe sous le ticket qui livre cet écran ; à sa place, le ticket reçoit un parcours sans interface au format de `lot.md` (SQL, API ou commande, tiré du code livré) ;
   - tests rouges hors spec → section « Tests rouges hors spec » d'`etat.md` : ajoute les nouveaux à ⬜ avec la spec qui les a vus, passe à ✅ ceux qui sont repassés verts.
4. Quand tous les tickets d'une spec sont fermés, ferme la spec.
5. Recalcule la frontière et relance.

Terminé quand la frontière est vide et qu'aucun sous-agent ne tourne.

## 3. Revue

Lance le skill `code-review` (mattpocock) sur la branche d'intégration, depuis son point de départ. Confie toutes les corrections demandées à un seul sous-agent `spec-implementer`, avec la liste des points en prompt à la place d'une spec, sur une branche `revue-<label>`. Il rend un seul commit `refactor(revue): …`, que tu fusionnes comme une spec. Reporte ensuite les remarques de la revue sous les tickets dans `etat.md`, et ajoute-les à ce même commit par `git commit --amend`.

Terminé quand chaque point de la revue est corrigé ou noté en remarque dans `etat.md`.

## 4. Rapport

La branche d'intégration doit compter un commit par ticket livré, un `docs(lot)` par spec, un pour la revue et un pour la création d'un lot express, rien d'autre. Ne supprime rien en cours de route. Une fois tout le lot fusionné, supprime les worktrees des sous-agents, leurs branches `spec-*` et `revue-*` et les branches `worktree-agent-*` du harness, mais garde le worktree d'intégration. Supprime les branches depuis le worktree d'intégration (`git -C <worktree d'intégration> branch -d spec-<n>`) : elles y sont fusionnées en avance rapide, alors que `-d` les refuse depuis la branche de départ. `revue-*` fait exception, car son commit a été amendé avec les remarques : vérifie que `git diff --stat revue-<label> lot/<label>` ne touche que `docs/lots/`, puis supprime-la par `-D`. Les tests en Docker laissent des fichiers qui appartiennent à root : supprime-les par `docker run --rm -v <dossier des worktrees>:/w alpine rm -rf …` avant `git worktree remove`.

Une fois le nettoyage fait, fusionne la branche d'intégration en `--no-ff` dans la branche de départ, depuis le checkout de l'utilisateur. S'il n'est plus sur la branche de départ, arrête-toi et signale-le. Des modifications non commitées n'empêchent pas la fusion si elles ne touchent aucun fichier modifié par le lot (`git merge` refuse de lui-même dans le cas contraire) : mentionne-les dans le rapport. Puis avance `lot/<label>` sur la branche de départ en `--ff-only` dans le worktree d'intégration. Les deux branches pointent alors sur le même commit.

`lot/<label>` et son worktree servent d'un lancement à l'autre tant que le lot a des tickets ouverts : on y reprend la branche de départ retenue et les fusions suivantes. Si plus aucun ticket du lot n'est ouvert (`gh issue list --label <label> --state open` vide), supprime-les : fichiers root du worktree d'intégration par `docker run … alpine rm -rf`, `git worktree remove`, `git branch -d lot/<label>` (fusionnée dans la branche de départ), puis `git config --unset branch.lot/<label>.depart`.

Avec `--observe`, lis ensuite `.claude/references/observateur.md` et suis-le pour `/implement-lot`, dans ta session et non en sous-agent : tu sais déjà ce qui s'est passé à chaque étape. Tu y écris le bilan de consommation du lancement dans `.claude/reports/optimisation/`, sans le commiter. Sans `--observe`, passe directement au rapport.

Termine par ce rapport, tiré d'`etat.md`, de `recette.md` et de `boilerplate.md`, limité aux tickets de ce lancement. Il doit se lire d'un coup d'œil : une ligne par élément, phrases courtes, aucune section vide (omets-la).

```markdown
## Lot <label> — <n> tickets livrés

Fusionné dans `<branche de départ>` (<commit de fusion>) · `lot/<label>` alignée · worktree `<chemin>` (ou : lot terminé, `lot/<label>` et son worktree supprimés)
Consommation (avec `--observe`) : <total éq.>, surtout <étape la plus coûteuse> · piste : <meilleure piste> ([bilan](<lien>))

### ⚠️ À trancher
- [ ] #<n> <décision attendue de l'utilisateur, en une phrase>

### 🔴 Tests rouges hors spec
- `<test>` — vu par la spec #<n> : <ce qu'il semble toucher>

### 🧪 À tester ([recette.md](<lien>))
**#<n> <titre du ticket>**
- [ ] <nom court du parcours> : <action> → <attendu>
- [ ] <nom court du parcours> (sans interface, <SQL | API | commande>) → <attendu>
  ```
  <requête, appel curl ou commande>
  ```

### 📋 Specs réalisées
| Spec | Tickets |
|---|---|
| #<spec> | #<n>, #<n> |

### ✅ Livré
**#<spec> <titre de la spec>**
- [x] #<n> <titre> (<commit>)
  - <remarque utile à l'utilisateur, une ligne>
  - Fichiers :
    - [<chemin>](<chemin>) : <pourquoi ce fichier, ce qu'on doit y trouver>

**Revue**
- [x] Revue (<commit>)
  - Fichiers :
    - [<chemin>](<chemin>) : <point de revue corrigé>

### ❓ Bloqué
- #<n> <titre> : <question>

### ⏸️ Hors frontière
- #<n> <titre> — bloqué par #<n>

### 🧩 Boilerplate
- #<n> <notion> : <remarque d'implémentation ajoutée>
```

« À trancher » rassemble les remarques qui attendent une décision de l'utilisateur (comportement à valider, écart avec la spec). Elles restent aussi sous leur ticket dans `etat.md`. Les autres remarques vont sous « Livré ». « À tester » ne propose que des parcours jouables à la fin de ce lancement : aucun parcours sur un écran pas encore livré. Un parcours sans interface y garde son mode opératoire en bloc de code, prêt à copier. « Specs réalisées » est une table : une ligne par spec traitée par ce lancement, avec les seuls numéros de ses tickets faits, sans titre ni explication. « Livré » range les tickets sous leur spec, dans l'ordre de « Specs réalisées ». Les fichiers de « Livré » viennent des comptes rendus des sous-agents : reprends-les tous, dans leur ordre et avec leur pourquoi, chacun en lien markdown dont la cible est le chemin depuis la racine du dépôt (cliquable depuis le checkout de l'utilisateur, où le lot vient d'être fusionné). Si un compte rendu n'en donne pas, complète par `git show --stat --format= <sha>` et écris le pourquoi à partir du diff. « Tests rouges hors spec » liste ceux encore à ⬜ dans `etat.md`.
