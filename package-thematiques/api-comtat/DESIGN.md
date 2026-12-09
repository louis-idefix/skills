# DESIGN.md — ce que voit l'utilisateur d'une application API Comtat

Tout ce qui est visible dans une application SaaS API Comtat (IDRABO, DETVTS, DAS…) : principes d'UX,
écrans, design system, composants, textes. L'architecture du code est dans `src/frontend/AGENTS.md`.

**Ce fichier et ses annexes font foi.** Ils remplacent la charte de `api_comtat_devtools/UI/`
(abandonnée). Le code de référence est le **core** du boilerplate (`components/core/`, `features/core/`,
`features/table-style.ts`, `app/globals.css`) : un chemin cité existe dans toutes les applications.

**Comment lire :** ce fichier est court et se lit toujours avant d'écrire un écran. Les détails sont
dans `design/` (chemins relatifs à `src/frontend/`) : n'ouvrir que les annexes de la tâche.

| Je dois… | Lire |
|---|---|
| choisir une couleur, une taille de texte, un rayon, une ombre, une icône | `design/foundations.md` |
| créer une page, une section du dossier, une carte, des onglets, toucher à la nav ou au responsive | `design/shell-and-pages.md` |
| dessiner un bouton, un badge, un menu, une alerte, un switch, une palette de recherche | `design/components.md` |
| créer une modale, un panneau latéral, une confirmation de suppression | `design/dialogs.md` |
| écrire un formulaire | `design/forms.md` |
| écrire une table, une table de résultat, une grille éditable | `design/tables.md` |
| afficher un chargement, une erreur, un succès, un enregistrement auto ; écrire un libellé ou un texte | `design/feedback-and-text.md` |
| concevoir un parcours ou une fonction nouvelle | `design/journeys.md` |
| vérifier l'accessibilité | `design/accessibility.md` |

Quand un besoin n'est couvert nulle part : chercher dans l'application l'écran qui dessine déjà la même
chose et le reprendre ; sinon demander, puis écrire la décision dans l'annexe concernée (voir « Faire
évoluer »). Un écart entre ces fichiers et le code se corrige dans le code, sauf si c'est le document
qui est en retard.

---

## Principes d'expérience

1. **Le confort d'abord.** Les applications remplacent des logiciels WinDev : l'écran WinDev dit *quel
   besoin* existe, jamais *comment* le dessiner. Un nouvel écran demande moins d'effort que l'ancien
   (moins de clics, moins de saisie, valeurs reprises). Ce qui est devenu inutile n'est pas reproduit.
2. **On n'invente pas de design.** Table, modale, panneau, carte, badge : tout a déjà été dessiné au
   moins une fois. On reprend l'existant avant d'écrire une classe.
3. **Une aide au calcul, permissive.** On **avertit** (badge « À compléter », alerte « À vérifier »)
   plutôt que de refuser. Pas de limite de longueur sur les textes, pas de rôle inventé : qui accède à
   un dossier peut tout modifier dedans. Un élément supprimé laisse ses dépendants en place, avec un
   avertissement.
4. **Le front affiche, le backend décide.** Tri par défaut, regroupements, états calculés, droits
   (`permissions.can_manage`) arrivent prêts du backend. Restent côté front : état d'interface,
   formatage, filtre / tri / pagination de ce qui est affiché.
5. **Périmètre minimal.** On dessine le besoin visible, pas d'option ni d'écran « pour plus tard ».
6. **Tout part du dossier.** Le dossier (une société suivie) est l'unité de travail : on y trouve tout
   ce qui le concerne et on agit sans quitter sa page.
7. **Effet visible immédiatement.** Chaque action donne un retour : bouton en cours, toast, ligne mise
   à jour, indicateur d'enregistrement. Rien ne se passe « en silence ».

---

## Écrans et conteneurs

Une application a **peu de pages** et beaucoup de modales.

| Route | Écran |
|---|---|
| `/` | Accueil « Vos dossiers » : récemment ouverts, onglets suivis / tous, création, import (admin) |
| `/folders/[id]` | Page du dossier : en-tête d'identité, une section-carte par notion métier |
| `/support` | Contacter le support |

Une nouvelle fonction s'ouvre dans une **modale** depuis la page où elle sert. Une nouvelle page ne se
crée que pour un espace de travail où l'on navigue longtemps (cas rare : le demander).

| Besoin | Conteneur |
|---|---|
| Créer, modifier, consulter un résultat, calculer, importer | Modale |
| Choisir dans une liste annexe pendant qu'un formulaire est ouvert | Panneau latéral `Sheet` |
| Confirmer une suppression | Petite modale de confirmation |
| Action secondaire d'une ligne ou du compte | `DropdownMenu` |
| Référentiel du site (barèmes, conventions…) | Modale ouverte depuis la sidebar |

---

## Règles transverses

- **Couleurs par tokens uniquement**, un seul bleu (le bleu foncé `brand` / `primary`). Tout écran est
  juste en clair **et** en sombre.
- **Composants** : shadcn (`components/ui/`, sur `@base-ui/react`) et `components/core/` ; jamais
  d'élément HTML écrit à la main quand ils l'ont.
- **Une seule action pleine** par en-tête et par pied de modale, placée **en dernier**.
- **Libellés** sur le modèle commun (« Nouveau X », « Créer le X », « Création... », « X créé ») :
  `design/feedback-and-text.md`.
- **Textes** en français, vouvoiement, une ou deux phrases, dans les mots de l'utilisateur : jamais de
  nom de colonne, de code technique ou de règle de format.
- **Boutons-icônes** avec un `aria-label` qui nomme l'objet.
- **Tests** : les boutons se ciblent par `data-testid`, jamais par leur texte. Nommage kebab-case
  `{notion}-{action}` (`employee-create`, `calculations-next-page`) ; composant partagé : identifiant
  générique (`delete-confirm`, `import-submit`, `pdf-download`). Tout bouton d'ouverture, de
  validation, de filtre et de pagination en porte un.

---

## Interdits

- Couleur en dur (`#…`, `bg-white`, `text-black`, `gray-*`, `slate-*`, `blue-*`…) ; bleu vif `accent`
  en fond ou en bordure ; `dark:` sans justification.
- Rayon, ombre ou espacement « à l'œil » : reprendre ceux de `design/foundations.md`, ou ajouter un
  token et mettre l'annexe à jour.
- Autre police qu'Instrument Sans et JetBrains Mono ; autres icônes que lucide.
- Élément écrit à la main quand shadcn ou `components/core` l'a ; modification de `components/ui` pour
  un besoin local ; `npx shadcn add --overwrite`.
- Composant de table générique ; deux techniques de table pour un même rendu.
- Tri, regroupement, calcul de droits ou d'état dans un composant.
- Écran recopié de WinDev, limite de longueur, refus là où un avertissement suffit.
- Nouvelle page quand une modale suffit ; deux boutons pleins dans un même en-tête ou pied.
- `useMemo` / `useCallback` (React Compiler) ; `console.log` oublié.

---

## Checklist avant de livrer un écran

- [ ] Un écran équivalent existait : je l'ai repris.
- [ ] Le parcours demande moins d'effort que l'écran WinDev ; rien d'inutile n'est reproduit.
- [ ] Conteneur juste (page, modale, sheet, confirmation), taille de modale de `design/dialogs.md`.
- [ ] Tokens uniquement ; vérifié en clair et en sombre.
- [ ] Libellés et textes selon `design/feedback-and-text.md`.
- [ ] États traités : chargement, vide, en cours, succès, erreur, avertissement.
- [ ] Une seule action pleine par en-tête et par pied, placée en dernier.
- [ ] `aria-label` sur les boutons-icônes, `data-testid` sur les boutons testés.
- [ ] Vérifié à 375, 768 et 1280 px.
- [ ] Si un patron nouveau est né, il est écrit dans l'annexe concernée.

---

## Faire évoluer ce document

`DESIGN.md` et le dossier `design/` existent en trois exemplaires **identiques** :

- `skills/package-thematiques/api-comtat/` (source, copiée dans chaque nouvelle application) ;
- `api_comtat_boilerplate/src/frontend/` ;
- `src/frontend/` de chaque application.

Une décision de design se prend dans une application, s'écrit dans l'annexe concernée, puis se reporte
dans les deux autres exemplaires. Ce fichier reste court : un détail va dans une annexe, une nouvelle
annexe s'ajoute au tableau « Je dois… ». Un chemin cité pointe vers le core ; un patron né dans une
feature métier est décrit sans chemin, et son composant passe dans `components/core` dès qu'il sert à
plus de trois endroits.
