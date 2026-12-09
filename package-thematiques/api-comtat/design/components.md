# Composants : boutons, badges, menus, palette, alertes, réglages

Annexe de `DESIGN.md`. Modales et panneaux : `design/dialogs.md`.

Base : shadcn style `base-nova` sur **`@base-ui/react`** (pas Radix : composition par `render={…}`, pas
`asChild` ; un `Button` rendu en lien prend aussi `nativeButton={false}`). Composants dans
`components/ui/` : personnalisés, donc jamais écrasés (`npx shadcn add` sans `--overwrite`) ni modifiés
pour un besoin local ; on les habille par `className`. Briques maison communes : `components/core/`.
`cn` s'importe de `"cn"`.

## Boutons

| Usage | Rendu |
|---|---|
| Action principale de page | `Button` · `h-10 gap-2 rounded-[10px] px-4 font-semibold` · icône avant le texte |
| Valider une modale | `Button type="submit"` · `h-10 rounded-[10px] px-[18px] font-semibold` · `disabled={pending}` |
| Annuler / Fermer une modale | `DialogClose render={<Button type="button" variant="outline" className="h-10 rounded-[10px] px-4 font-semibold" />}` |
| Action secondaire d'une modale (PDF, « Calculer » après un premier calcul) | `variant="outline"` · `h-10 rounded-[10px] px-4 font-semibold` |
| Bouton de section | `variant="outline"` · `h-9 gap-2 rounded-[10px] px-3.5 font-semibold` |
| « Ouvrir » sur une ligne ou une carte | voir `FolderRowActions` (`features/core/folders/atomics/elements.tsx`) |
| Modifier une ligne | `variant="ghost" size="icon"` + `tableActionButton` · `Pencil` |
| Supprimer une ligne | `variant="destructive" size="icon"` + `tableActionButton` · `Trash2` |
| Confirmer une suppression | voir `design/dialogs.md` |
| Filtre « à compléter » | `variant="warning"` avec `aria-pressed` |
| Lien d'action dans un texte | `variant="link"` (« Effacer la recherche ») |
| Action discrète dans un bloc | `variant="ghost" size="sm"` · `text-primary` |
| Bouton carré à côté d'un champ (« + » créer) | `variant="outline" size="icon"` · `size-10 rounded-[10px]` |

Pendant l'action : bouton `disabled`, libellé « Verbe... » (`design/feedback-and-text.md`).

## Badges et puces

Tous en `Badge` shadcn, `rounded-md text-[11px] font-semibold`. Références : `StatusBadge`,
`HiddenBadge` (`features/core/folders/atomics/elements.tsx`), `AdminBadge`
(`components/core/user-identity.tsx`).

| Badge | Classes | Exemple |
|---|---|---|
| État positif | `border-success/30 bg-success-foreground text-success` | « Actif », « Terminée » |
| Avertissement | `border-warning/30 bg-warning-foreground text-warning` + `TriangleAlert` | « À compléter », « En sommeil » |
| Négatif | `border-destructive/30 bg-destructive-foreground text-destructive` | « Radié » |
| Neutre informatif | `variant="secondary"` · `border-muted-foreground/50 text-muted-foreground` + `title` explicatif | « Masqué » (`Lock`), « Importé » |
| Mise en avant | `variant="outline"` · `border-primary/40 bg-card text-primary` | « Modifiable » |
| En cours | `bg-primary text-primary-foreground` | étape « En cours » |
| Compteur | `rounded-md bg-muted px-2 py-[3px] font-mono text-xs font-normal text-muted-foreground` | `42` |

Une donnée manquante qu'on peut compléter s'affiche **à sa place** par le badge « À compléter » : la
cellule ne reste pas vide.

## Menus

`DropdownMenu` : item au survol `bg-brand` texte blanc (déjà dans le composant). Menu du compte :
`side="bottom" align="end" sideOffset={12} className="min-w-56"`. Action destructive en dernier,
`variant="destructive"`, et elle ouvre la confirmation.

## Palette de recherche (Ctrl K)

`features/core/folders/dialog/search.tsx`, montée une fois dans le layout : `CommandDialog` en haut de
l'écran, recherche faite par le backend après 200 ms sans frappe, élément actif `bg-brand`, pied qui
rappelle les touches en `Kbd`. Une autre palette (autre objet à retrouver parmi des centaines) reprend
ce fichier.

## Alertes, infobulles, réglages

- **`Alert`** : message **persistant** à lire avant d'agir (avertissements d'un calcul, résultat
  périmé, erreur de chargement de page). Variante par défaut + `TriangleAlert` pour un avertissement,
  `variant="destructive"` pour une erreur.
- **Infobulle** : `title` natif pour compléter un badge, une icône ou un texte tronqué ; `Tooltip` avec
  une icône `Info` (`aria-label="En savoir plus"`) seulement pour expliquer un champ (prop `tooltip`
  de `CheckboxField`).
- **`Switch size="lg"`** : réglage oui / non. Dans un formulaire, c'est `CheckboxField` (libellé à
  gauche, switch à droite). Réglage à effet immédiat : `SwitchRow`
  (`features/core/folders/atomics/fields.tsx`), état optimiste.
- **`Toggle`** : bascule d'une ligne (« Suivre » / « Suivi »,
  `features/core/folders/atomics/follow-toggle.tsx`), effet immédiat et optimiste.
- **`Kbd`** : raccourcis clavier uniquement.
- **PDF** : `features/core/pdf/pdf-download-button.tsx` (« Télécharger en PDF »), dans le pied de la
  modale qui montre le résultat.
