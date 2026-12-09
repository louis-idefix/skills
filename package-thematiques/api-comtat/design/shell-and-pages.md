# Coque, pages, sections, responsive

Annexe de `DESIGN.md`.

## Coque de l'application

```
┌────────────────────────────────────────────────────────────────┐
│ NavigationTop : NOM  [🔍 Rechercher un dossier   Ctrl K]  (LC▾)│
├─────────────┬──────────────────────────────────────────────────┤
│ Navigation  │                                                  │
│ Side        │   contenu de la page (seule zone qui défile)     │
│ bg-brand    │                                                  │
│ 268 px, lg+ │                                                  │
└─────────────┴──────────────────────────────────────────────────┘
```

Fichiers : `app/(app)/layout.tsx` (charge les données du chrome et les expose par `AppDataProvider`),
`components/core/navigation-top.tsx`, `components/core/navigation-side.tsx`.

- **Nav du haut** : nom de l'application, déclencheur de la palette Ctrl K (faux champ dès `sm`, loupe
  seule en mobile), avatar rond (initiales, couleur d'identité) qui ouvre le menu du compte : email
  (+ « (admin) »), « Retour au portail », thème, « Contacter le support ».
- **Sidebar** (`bg-brand`, textes `brand-foreground` à 70 %, 100 % au survol et sur l'élément actif) :
  1. entrées des référentiels et préférences (chacune ouvre sa modale) ;
  2. « Dossiers » (lien vers l'accueil) avec un « + » de création ;
  3. groupe « Suivis » : filtre, puis liste des dossiers suivis, hauteur bornée, défilement.

  Classes d'item à reprendre telles quelles : `navItem`, `activeNavItem`, `folderItem` de
  `navigation-side.tsx`. Un item qui ouvre une modale est un `Button variant="ghost"` habillé de
  `navItem` (`justify-start`).
- **Mobile** (sous `lg`) : la sidebar est masquée ; on navigue par la palette de recherche et l'accueil.

## Gabarit d'une page

Références : `app/(app)/page.tsx` (accueil), `app/(app)/support/page.tsx`.

```tsx
<div className="grid w-full grid-cols-1 bg-background">
  <main className="flex min-w-0 flex-col gap-6 px-4 pt-5 pb-10 sm:px-6 lg:gap-7 lg:px-9 lg:pt-7 lg:pb-12">
    <header className="flex flex-wrap items-end justify-between gap-4">
      <div className="min-w-0">
        <div className="mb-1.5 font-mono text-xs tracking-[0.08em] text-subtle uppercase">{contexte}</div>
        <h1 className="text-[28px] font-semibold tracking-[-0.025em]">{titre}</h1>
      </div>
      <div className="flex w-full flex-col gap-2 sm:w-auto sm:flex-row">{/* actions */}</div>
    </header>
    {/* sections */}
  </main>
</div>
```

- **Surtitre** = le contexte (site, « Dossier », « Aide »). **Titre** = ce qu'on regarde.
- **Actions de page** à droite de l'en-tête, pleine largeur en mobile. Une seule action pleine
  (`Button` par défaut, `h-10 gap-2 rounded-[10px] px-4 font-semibold`), placée en dernier ; les autres
  en `outline`.
- Badges d'état à droite du titre (`flex flex-wrap items-center gap-3`).

## Section-carte (une notion métier dans une page)

Chaque notion du dossier a sa vue `features/<notion>/<notion>.view.tsx`, dessinée ainsi :

```tsx
<section aria-labelledby="employees" className="rounded-[18px] border border-border bg-card shadow-card">
  <div className="flex flex-wrap items-center justify-between gap-3 px-4 py-3.5 sm:px-[22px]">
    <h2 id="employees" className="text-[15px] font-semibold text-label">Salariés</h2>
    <div className="flex flex-wrap gap-2">{/* import (icône) puis ajout */}</div>
  </div>
  {/* table, ou état vide */}
</section>
```

- Titre au pluriel, sans compteur (le total est dans le pied de table).
- Boutons de section : `variant="outline"`, `h-9 gap-2 rounded-[10px] px-3.5 font-semibold`, icône +
  texte (« Ajouter un salarié », « Nouveau calcul ») ; l'import est une icône `Upload` seule avec
  `aria-label` et `title` « Importer des salariés ».
- Vide : `<p className="border-t border-muted px-4 py-6 text-sm text-muted-foreground sm:px-[22px]">Ce
  dossier n'a encore aucun salarié.</p>`.
- Plusieurs sections côte à côte : `grid grid-cols-1 gap-6 xl:grid-cols-[70%_1fr]`, la plus importante
  à gauche.
- Section posée sur le fond sans carte : `flex flex-col gap-3.5` et un `h2` de section.

## Carte d'entité

Référence : `features/core/folders/atomics/recent-cards.tsx`. Carte entièrement cliquable par un lien
**étiré** (`after:absolute after:inset-0 after:rounded-[18px]`), conteneur `relative`, boutons
éventuels en `relative z-10` (jamais de bouton dans un `<a>`). Monogramme `FolderMonogram`, titre
`line-clamp-2`, pied séparé par `border-t border-muted`, flèche `ArrowRight` qui passe en `primary` au
survol. Grille `grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4`.

## Onglets

Deux listes longues sur le même sujet (suivis / tous) : `Tabs` habillé en section-carte, `TabsList
variant="line"`, compteur dans chaque déclencheur. Référence : `features/core/folders/folders-view.tsx`.
Pas d'onglets dans une modale : on y empile des sous-parties.

## Responsive

Vérifier à 375, 768 et 1280 px.

| Largeur | Ce qui change |
|---|---|
| `< sm` (640) | marges `px-4` ; actions d'en-tête empilées pleine largeur ; recherche pleine largeur ; modales plein écran ; phrase d'info du pied de modale masquée ; palette réduite à la loupe |
| `md` (768) | en-têtes de table visibles, colonnes secondaires affichées ; deux colonnes dans les grandes modales |
| `lg` (1024) | sidebar visible ; marges `px-9` |
| `xl` (1280) | sections du dossier côte à côte ; cartes sur 3 ou 4 colonnes |

`min-w-0` sur tout enfant flex / grid qui contient du texte tronqué, `minmax(0,…)` dans les gabarits
de grille.
