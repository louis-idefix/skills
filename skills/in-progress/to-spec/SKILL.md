---
name: to-spec
description: "Transforme la conversation en spec et la publie sur le tracker du projet : pas d'interview, juste la synthèse de ce qui a déjà été discuté."
disable-model-invocation: true
---

Ce skill part du contexte de la conversation et de ta compréhension du code pour produire une spec. N'interroge PAS l'utilisateur : synthétise seulement ce que tu sais déjà.

Le tracker et le vocabulaire des labels de tri sont décrits dans `docs/agents/issue-tracker.md` et `docs/agents/triage-labels.md`.

## Processus

1. Explore le dépôt pour comprendre l'état actuel du code, si ce n'est pas déjà fait. Utilise le vocabulaire du glossaire du projet dans toute la spec, et respecte les ADR du périmètre que tu touches.

2. Esquisse les coutures de test, c'est-à-dire les points où tu vas tester la fonctionnalité. Préfère les coutures existantes aux nouvelles. Prends la couture la plus haute possible. Si de nouvelles coutures sont nécessaires, propose-les au point le plus haut possible. Moins il y a de coutures dans le code, mieux c'est : l'idéal est d'en avoir une seule.

Vérifie avec l'utilisateur que ces coutures correspondent à ses attentes.

3. Rédige la spec avec le template ci-dessous, puis publie-la sur le tracker du projet. Applique le label de tri `ready-for-agent` : pas besoin d'autre tri.

<spec-template>

## Problème

Le problème que rencontre l'utilisateur, de son point de vue.

## Solution

La solution au problème, du point de vue de l'utilisateur.

## User stories

Une LONGUE liste numérotée de user stories. Chaque user story suit ce format :

1. En tant que <acteur>, je veux <fonctionnalité>, afin de <bénéfice>

<user-story-example>
1. En tant que client d'une banque mobile, je veux voir le solde de mes comptes, afin de mieux décider de mes dépenses
</user-story-example>

Cette liste doit être très complète et couvrir tous les aspects de la fonctionnalité.

## Décisions d'implémentation

La liste des décisions d'implémentation prises. Elle peut contenir :

- les modules à construire ou à modifier ;
- les interfaces de ces modules qui changent ;
- les précisions techniques du développeur ;
- les décisions d'architecture ;
- les changements de schéma ;
- les contrats d'API ;
- les interactions particulières.

N'inclus PAS de chemins de fichiers ni d'extraits de code : ils deviennent vite obsolètes.

Exception : si un prototype a produit un extrait qui exprime une décision plus précisément qu'un texte (machine à états, reducer, schéma, forme d'un type), intègre-le dans la décision concernée et précise brièvement qu'il vient d'un prototype. Ne garde que ce qui porte la décision : pas une démo qui tourne, seulement l'essentiel.

## Décisions de test

La liste des décisions de test prises. Inclus :

- ce qui fait un bon test (ne tester que le comportement externe, pas les détails d'implémentation) ;
- les modules qui seront testés ;
- les tests existants similaires dans le code, à prendre pour modèle.

## Hors périmètre

Ce qui n'entre pas dans le périmètre de cette spec.

## Notes complémentaires

Toute autre note utile sur la fonctionnalité.

</spec-template>
