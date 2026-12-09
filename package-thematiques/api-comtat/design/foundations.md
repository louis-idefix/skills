# Fondations : couleurs, thème, typographie, formes, icônes

Annexe de `DESIGN.md`. Valeurs définies dans `app/globals.css`.

## Couleurs

Toujours par **tokens** (`bg-primary`, `text-subtle`…) : `:root` pour le clair, `.dark` pour le sombre,
exposés à Tailwind par `@theme inline`. Jamais de couleur en dur.

| Token | Clair | Usage |
|---|---|---|
| `background` | `#f4f5f8` | fond de page, colonnes des grandes modales |
| `foreground` | `#15192b` | texte principal |
| `card` / `popover` | `#ffffff` | cartes, sections, pieds de modale, menus |
| `brand` | `#0b1f52` | sidebar, en-tête des modales et des panneaux, voile `bg-brand/45`, élément actif d'un menu ou de la palette |
| `primary` / `primary-hover` | `#0f2a6f` / `#1a3f9c` | bouton principal, liens, textes et bordures de mise en avant, onglet actif, pastille d'étape |
| `secondary` / `muted` | `#eef0f5` | puces de compteur, séparateurs internes (`border-muted`) |
| `muted-foreground` | `#5b6178` | texte secondaire, descriptions |
| `subtle` | `#7a8098` | texte tertiaire : surtitre, méta, en-têtes de colonne, aides, icônes de recherche |
| `label` | `#3a4059` | libellés de champ, titres de section |
| `success` | `#1f8a4c` | actif, terminé, enregistré |
| `warning` | `#8a5b00` | à compléter, à vérifier, en sommeil, admin |
| `destructive` | `#b42318` | erreur, suppression, radié |
| `border` / `input` | `#e6e8ef` / `#d9dce6` | bordure des cartes / des champs et boutons secondaires |
| `ring` | `#0f2a6f` | anneau de focus |
| `surface-subtle` | `#fafbfd` | fond de recherche, survol d'une ligne |
| `divider` | `#f1f2f6` | séparateur entre lignes |
| `inactive` | `#cfd3de` | switch décoché, pastille inactive |
| `faint` | `#b0b4c4` | texte désactivé (pagination, tri inactif) |
| `input-background` | `#ffffff` | fond des champs |
| `identity-1..5` (+ `-tint`) | navy, vert, violet, ambre, teal | monogrammes et avatars, **uniquement** via `utils/palette.ts` |

- **Un seul bleu : le bleu foncé.** `brand` pour les surfaces, `primary` pour textes, bordures et
  teintes (`text-brand` devient illisible en sombre). Le bleu vif `accent` ne sert qu'au surlignage
  d'une recherche (`<mark className="rounded-[3px] bg-accent/15 text-foreground">`).
- **Statuts :** `success` / `warning` / `destructive` = couleur du **texte**, `*-foreground` = **fond
  teinté**. Étiquette d'état : `border-{état}/30 bg-{état}-foreground text-{état}`.
- **Couleur d'identité** : `softwareTone(clé)` → `{ color, tint }`, `avatarColor(email)`,
  `initialsFromEmail(email)` ; attribution stable par hachage.

## Thème sombre

Thème « nuit bleue » complet dans `globals.css`. Clair par défaut, sombre au choix de l'utilisateur
(menu avatar), retenu par `next-themes` (`components/core/theme.tsx`), sans suivre le système. Tout
passant par les tokens, un écran est juste dans les deux thèmes sans effort. Un `dark:` dans un
composant est une exception justifiée en commentaire (seul cas : fond d'un `InputGroup` posé sur la
sidebar).

## Typographie

`font-sans` = Instrument Sans, `font-mono` = JetBrains Mono (codes, matricules, dates de liste,
compteurs, surtitres, touches). Titres en `font-semibold` ; `font-bold` réservé aux initiales et
monogrammes.

| Rôle | Classes |
|---|---|
| Nom de l'application (nav du haut) | `text-xl font-semibold sm:text-[28px] lg:-mb-2` |
| Surtitre de page | `mb-1.5 font-mono text-xs tracking-[0.08em] text-subtle uppercase` |
| Titre de page (h1) | `text-[28px] font-semibold tracking-[-0.025em]` |
| Méta sous le titre | `mt-1 text-[13px] text-subtle`, éléments séparés par ` · ` |
| Titre de section (h2) | `text-[15px] font-semibold text-label` |
| Titre de grande modale, de colonne de modale | portés par `CustomDialogHeader` / `CustomDialogColumn` (22 px) |
| Sous-partie d'un formulaire (h3) | `text-[17px] font-semibold tracking-[-0.01em]` |
| Titre de carte | `text-base font-semibold tracking-[-0.01em]` |
| Corps | `text-sm` |
| Description | `text-sm text-muted-foreground` |
| Petit texte, méta, pied de table | `text-[13px] text-subtle` |
| Aide de champ | `text-xs text-subtle` |
| En-tête de colonne, intertitre de sidebar | `text-xs font-semibold tracking-[0.06em] text-subtle uppercase` (sidebar : `text-[11px]`) |
| Badge | `text-[11px] font-semibold` |

Texte venant de la base dans un espace contraint : `truncate` (avec `title` pour le texte complet) ou
`line-clamp-2` sur une carte.

## Rayons, ombres, espacements

| Rayon | Où |
|---|---|
| `rounded-[22px]` | grande modale |
| `rounded-[18px]` | section-carte, carte d'entité, palette Ctrl K |
| `rounded-[14px]` | carte posée dans une modale |
| `rounded-xl` | item principal de sidebar, conteneur de table dans une modale |
| `rounded-[10px]` | boutons h-9 / h-10, champs, monogramme 40 px |
| `rounded-lg` | petits boutons, item de second niveau de sidebar |
| `rounded-md` | badges et puces |
| `rounded-full` | avatar, pastille d'étape, pastille de statut |
| `rounded-tr-[50px]` | coin haut droit de la sidebar |

| Ombre | Où |
|---|---|
| `shadow-card` | section-carte, carte au repos |
| `shadow-card-hover` (+ `hover:border-input`, `transition-[box-shadow,border-color]`) | carte cliquable au survol |
| `shadow-modal` | modales, palette |
| `shadow-thumb` | pastille de switch |

| Espacement | Valeur |
|---|---|
| Marges du `<main>` | `px-4 pt-5 pb-10 sm:px-6 lg:px-9 lg:pt-7 lg:pb-12` |
| Entre blocs de page | `gap-6 lg:gap-7` |
| Grille de cartes | `gap-4` |
| Bords intérieurs d'une section-carte | `px-4 sm:px-[22px]`, `py-3.5` |
| Colonne de grande modale | `p-4 sm:p-8`, `gap-5` |
| Entre champs | `gap-5` ; libellé / champ `gap-1.5` |

## Icônes et mouvement

- Icônes `lucide-react` uniquement, taille par classe (`size-4` dans un bouton, `size-5` en sidebar et
  dans les boutons d'action de ligne). Une même action a toujours la même icône :

  | Action | Icône |
  |---|---|
  | ajouter | `Plus` |
  | modifier | `Pencil` |
  | supprimer | `Trash2` |
  | importer | `Upload` |
  | consulter | `Eye` |
  | avertir | `TriangleAlert` |
  | rechercher | `Search` |
  | réessayer | `RotateCw` |
  | suivre / suivi | `BookmarkPlus` / `BookmarkCheck` |
  | masqué | `Lock` |

- Mouvement discret : `animate-fade-up` pour une apparition, `motion-safe:` devant toute animation
  continue (spin, bounce). Pas d'animation décorative.
