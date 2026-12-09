# Tables

Annexe de `DESIGN.md`. Règles de code et squelette : `AGENTS.md`, partie Design.

**Une seule technique** : TanStack Table v9 rendu par le `Table` shadcn, colonnes et table dans le même
fichier (`features/<notion>/table/table.tsx`), aucun composant de table générique. Classes partagées dans
`features/table-style.ts` : toujours les importer plutôt que recopier. Référence :
`features/core/folders/table/all.tsx`.

| Constante | Rôle |
|---|---|
| `tableToolbar` | bandeau recherche / filtres / tri |
| `tableHeader`, `tableHead`, `tableHeadText` | en-têtes (petites capitales `text-subtle`) |
| `tableBody`, `tableRow`, `tableCell`, `tableEdges` | lignes (survol `surface-subtle`, séparateur `divider`), marges de bord |
| `tableEmptyCell` | ligne « aucun résultat » |
| `tableFooter`, `tablePageButton` | pied : total, page, Précédent / Suivant |
| `tableActionButton` | boutons d'action de ligne (40 px) |
| `stickyActionsColumn`, `stickyTableHeader` | colonne d'actions et en-tête collants |

## Anatomie d'une liste

```
┌ tableToolbar ──────────────────────────────────────────────────────┐
│ [🔍 Rechercher      ]  [Actifs] [⚠ À compléter]       Trier : [A][B]│
├ en-têtes ──────────────────────────────────────────────────────────┤
│ MATRICULE   NOM ▲          ENTRÉE       SALAIRE          ACTIONS   │
├ lignes ────────────────────────────────────────────────────────────┤
│ 0042        Dupont Jean    06/10/2016   2 450 €          [✎] [🗑]  │
├ tableFooter ───────────────────────────────────────────────────────┤
│ 42 salariés · Page 1 / 9                     [Précédent] [Suivant] │
└────────────────────────────────────────────────────────────────────┘
```

- **Recherche** : `InputGroup className="h-[38px] bg-surface-subtle sm:w-64"`, `SearchIcon
  className="text-subtle"`, placeholder « Rechercher », filtre sans accents ni casse.
- **Filtres** : boutons `aria-pressed` `h-[38px] rounded-[10px] px-3 text-[13px] font-semibold`, ou
  `ToggleGroup` segmenté quand les choix s'excluent. Le filtre « À compléter » est en `warning`. Un
  filtre utile par défaut est actif d'emblée (« Actifs »).
- **Tri** : bouton dans l'en-tête, icône `ArrowUp` / `ArrowDown` / `ArrowUpDown` (`size-3.5`,
  `text-faint` si la colonne n'est pas triée), `aria-sort` sur le `th`.
- Recherche, filtre ou tri **ramènent page 1** ; après une suppression, rester sur la dernière page
  existante.
- **Pagination** : 20 lignes pour une liste de page (accueil), **5** pour une section du dossier.
  Pied : « {n} salariés · Page x / y ».
- **Colonne d'actions** : dernière, en-tête « Actions » aligné à droite, `w-[124px] text-right` +
  `stickyActionsColumn`, boutons `flex justify-end gap-1`, `aria-label` qui nomme la ligne
  (« Modifier le salarié 0042 »). Ordre : consulter / actions métier, modifier, supprimer en dernier.
- **Ligne cliquable** : lien étiré dans la cellule principale (`FolderLabelCell`), `TableRow`
  `relative`, boutons en `relative z-10`.
- **Aucun résultat** : ligne `colSpan` en `tableEmptyCell` : « Aucun salarié ne correspond à
  « dup ». » + `Button variant="link"` « Effacer la recherche » ; filtre seul : « Aucun salarié à
  compléter. ». Liste vide sans filtre : état vide de la section (`design/shell-and-pages.md`), pas la
  table.
- **Mobile** : colonnes secondaires `hidden md:table-cell`, leur info en sous-ligne `text-[13px]
  text-subtle md:hidden` de la cellule principale ; l'en-tête entier se masque (`max-md:hidden`) quand
  il ne reste qu'une colonne utile.

## Formats de cellule

| Donnée | Rendu |
|---|---|
| Code, matricule, identifiant | `font-mono` |
| Date | `formatDate` (`utils/date.ts`) → `06/10/2026` ; en liste `font-mono text-[13px] text-muted-foreground` |
| Montant | `Intl.NumberFormat("fr-FR", { style: "currency", currency: "EUR" })`, arrondi à l'euro en liste, colonne `text-right tabular-nums` |
| Nombre, taux | `Intl.NumberFormat("fr-FR")` (2 décimales au plus), taux suivi de ` %`, `text-right tabular-nums` |
| Texte secondaire | `text-[13px] text-muted-foreground` |
| Zéro sans signification dans un barème | `<span className="text-muted-foreground/50">—</span>` |
| Valeur manquante à compléter | badge « À compléter » (`design/components.md`) |

## Tables de résultat (dans une modale)

- Conteneur `overflow-auto rounded-xl border border-muted bg-card` ; nombres `text-right tabular-nums`.
- **Totaux** dans `TableFooter`, ligne `font-semibold hover:bg-transparent`, premières colonnes
  fusionnées en « Total ».
- Chiffres clés sous la table : `<dl className="flex flex-col gap-1 text-sm sm:flex-row sm:justify-end
  sm:gap-8">` (`dt text-muted-foreground`, `dd font-semibold tabular-nums`).
- Résumé des paramètres au-dessus : `<dl className="grid grid-cols-2 gap-x-8 gap-y-3 text-sm
  sm:grid-cols-4">`.
- Les colonnes affichées suivent les paramètres du calcul. Regroupement au choix par un `SelectField`
  « Regrouper par » (`sm:max-w-xs`).

## Grilles éditables et barèmes

- Conteneur `max-h-[60dvh] overflow-auto rounded-xl border border-muted bg-card`, en-tête
  `stickyTableHeader`, première colonne collée `sticky left-0 z-[5] bg-card shadow-[inset_-1px_0]
  shadow-muted`, cellules `border-r border-muted p-0`.
- Cellule éditable : `<input>` sans bordure `h-9 w-full px-2 bg-transparent`, survol `bg-primary/10`,
  focus contour `ring`, erreur fond `destructive/10`. Entrée descend d'une ligne, Échap annule la
  saisie, 0 s'affiche vide.
- Changement de tranche : `border-t-2 border-t-muted` ; groupe de colonnes : `border-l border-muted`.
- Enregistrement automatique : `design/feedback-and-text.md`. Référence : IDRABO, grilles des droits
  acquis.
