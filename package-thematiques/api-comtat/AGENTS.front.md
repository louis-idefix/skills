<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.
<!-- END:nextjs-agent-rules -->

<!-- Tout ce qui suit est hors du bloc ci-dessus : `next dev` réécrit le contenu entre BEGIN et END. -->

# Guidelines architecture

## Feature

### Architecture

Le métier d'un logiciel se range à côté de `core` (auth et dossiers), sans dossier d'année : une seule version du code, mise à jour en continu. Une notion métier (salarié, établissement…) a son dossier `features/<notion>/` et son fichier `domains/<notion>.type.ts` :

```
features/<notion>/
├── atomics/              petits composants : champs du formulaire, badges, boutons
├── dialog/               modales, une par fichier : create.tsx, update.tsx, delete-confirmation.tsx,
│                         form.tsx (champs partagés par create et update)
├── sheet/                panneaux latéraux
├── table/                tables TanStack, une par fichier : table.tsx, ou <nom>.table.tsx s'il y en a plusieurs
├── tests/                tests de la notion : <composant>.spec.tsx
├── <notion>.view.tsx     composant principal, monté par la page
└── <notion>.server.ts    server actions de la notion

domains/
├── <notion>.type.ts      types de l'API, schémas zod des corps, constantes et libellés (*_LABELS)
└── core/
    ├── folder.ts, auth.ts  notions du core
    ├── errors.ts           code d'erreur du backend → message affiché (MESSAGES_BY_CODE)
    └── shared.ts           types communs : ActionResult, Stored

app/(app)/                pages (server components) : appellent les lectures de *.server.ts,
                          passent les données en props à la vue
```

Une notion rattachée au dossier (voir « Rattachement au dossier » dans `src/backend/CLAUDE.md`) s'affiche dans la page du dossier, `app/(app)/folders/[id]/page.tsx`, qui charge ses données et monte sa vue avec `folderId`. Le core (`features/core/folders/`) a la même structure, avec des noms antérieurs à la convention (`folders-view.tsx`, `domains/core/folder.ts`) : on lui emprunte le contenu des fichiers, pas leurs noms.

- **Server actions** (`<notion>.server.ts`, en tête `'use server'` et `import 'server-only'`) : tout appel au backend passe par `features/core/auth/api-fetch.ts`, qui porte le token. Une lecture pour une page utilise `apiFetch` et lève une erreur si la réponse n'est pas `ok` (`null` pour un 404 attendu) ; une recherche utilise `apiAction` ; une écriture utilise `apiMutation`, qui rafraîchit la page. Les deux dernières renvoient un `ActionResult` (`{ ok, data }` ou `{ ok: false, error, code }`) que le composant affiche.
- **Erreurs** : chaque `code` d'erreur métier du backend a son message dans `MESSAGES_BY_CODE` (`domains/core/errors.ts`).
- **Formulaires** : champs non contrôlés de `components/core/fields/`, lus à l'envoi par `readForm(form, schema)`, validés par `useSchemaValidation` (`hooks/`) avec le schéma zod de `domains/`. Les messages zod sont la copie exacte de ceux du backend. Modèle : `features/core/folders/dialog/create.tsx`.
- **Droits** : le front lit les permissions renvoyées par le backend (`folder.permissions.can_manage`) pour afficher ou masquer, il ne les recalcule pas.
- **Vérification** : `npx tsc --noEmit -p . --incremental false` et `npm run lint`, puis `npm test` (vitest, environnement `jsdom`, Testing Library) et l'essai dans le navigateur. Les tests se lancent dans le conteneur frontend (`docker exec ac_<PROJECT_NAME>_frontend npx vitest run`) : `node_modules` y est installé pour Alpine, ses binaires natifs ne se chargent pas depuis l'hôte.

### Tables

Les tables utilisent TanStack Table, colonnes et table dans le même fichier. Seules les fonctions communes à plusieurs tables vont dans `utils/<fonction>.ts`. L'objectif : qu'un développeur peu expérimenté entre dans le code d'une table sans effort. Rendu : `design/tables.md` ; règles de code et squelette : partie Design, plus bas.

# Design

Tout ce que voit l'utilisateur (parcours, thème, composants, tables, textes, états) est décrit dans `DESIGN.md`, à lire avant d'écrire un écran. Ici ne restent que les règles de code des tables.

## Tables : règles de code

- **TanStack Table v9** (`tableFeatures`, `createColumnHelper`, `useTable`, `FlexRender`), colonnes et table dans le même fichier. Les colonnes sont déclarées hors du composant quand elles ne dépendent pas d'un état ; sinon dedans (le React Compiler les recrée).
- Largeur et alignement d'une colonne passent par `meta.className` (`columnMeta: metaHelper<{ className?: string }>()`), appliqué à la fois au `TableHead` et au `TableCell` : `meta: { className: "w-32 text-right" }`. Colonne masquée sur mobile : `meta: { className: "hidden w-[120px] md:table-cell" }`.
- Données fournies par la table (listes de référence, callbacks) : `tableMeta: metaHelper<{ ... }>()`, lues dans la cellule par `table.options.meta!`.
- La saisie de recherche vit dans un `useState` passé en `state.globalFilter`, filtrée par `globalFilterFn` sur `normalize()` (`utils/normalize.ts`).
- Un filtre qui n'est pas une colonne affichée passe par une colonne masquée (`columnVisibility: { col: false }`) avec son `filterFn`.

### Squelette

```tsx
'use client'

import { useState } from "react"
import { SearchIcon } from "lucide-react"
import {
    FlexRender, columnFilteringFeature, columnVisibilityFeature, createColumnHelper, createFilteredRowModel,
    createPaginatedRowModel, createSortedRowModel, globalFilteringFeature, metaHelper, rowPaginationFeature,
    rowSortingFeature, tableFeatures, useTable,
} from "@tanstack/react-table"
import { cn } from "cn"
import { Button } from "@/components/ui/button"
import { InputGroup, InputGroupAddon, InputGroupInput } from "@/components/ui/input-group"
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table"
import { formatDate } from "@/utils/date"
import { normalize } from "@/utils/normalize"
import { tableBody, tableCell, tableEmptyCell, tableFooter, tableHead, tableHeader, tablePageButton, tableRow, tableToolbar } from "@/features/table-style"

type Item = { id: string; label: string; created_at: string }

// Chaque feature est opt-in : globalFilteringFeature exige columnFilteringFeature,
// getVisibleCells / getVisibleLeafColumns viennent de columnVisibilityFeature.
const features = tableFeatures({
    columnFilteringFeature,
    globalFilteringFeature,
    filteredRowModel: createFilteredRowModel(),
    rowSortingFeature,
    sortedRowModel: createSortedRowModel(),
    rowPaginationFeature,
    paginatedRowModel: createPaginatedRowModel(),
    columnVisibilityFeature,
    columnMeta: metaHelper<{ className?: string }>(),
})

const helper = createColumnHelper<typeof features, Item>()

const columns = helper.columns([
    helper.accessor("label", { header: "Libellé" }),
    helper.accessor("created_at", {
        header: "Créé le",
        cell: ({ getValue }) => <span className="font-mono text-[13px] text-muted-foreground">{formatDate(getValue())}</span>,
        meta: { className: "hidden w-[120px] md:table-cell" },
    }),
])

export function ItemTable({ items }: { items: Item[] }) {
    const [query, setQuery] = useState("")

    const table = useTable({
        features,
        columns,
        data: items,
        getRowId: (item) => item.id,
        globalFilterFn: (row, _id, value) => normalize(row.original.label).includes(normalize(String(value ?? "").trim())),
        getColumnCanGlobalFilter: (column) => column.id === "label",
        state: { globalFilter: query },
        onGlobalFilterChange: setQuery,
        initialState: { pagination: { pageIndex: 0, pageSize: 20 } },
    })

    const rows = table.getRowModel().rows
    const total = table.getFilteredRowModel().rows.length

    return (
        <div>
            <div className={tableToolbar}>
                <InputGroup className="h-[38px] bg-surface-subtle sm:w-64">
                    <InputGroupAddon><SearchIcon className="text-subtle" /></InputGroupAddon>
                    <InputGroupInput type="search" value={query} onChange={(e) => table.setGlobalFilter(e.target.value)} placeholder="Rechercher" aria-label="Rechercher un élément" />
                </InputGroup>
            </div>
            <Table>
                <TableHeader className={tableHeader}>
                    {table.getHeaderGroups().map((group) => (
                        <TableRow key={group.id} className="hover:bg-transparent">
                            {group.headers.map((header) => (
                                <TableHead key={header.id} className={cn(tableHead, header.column.columnDef.meta?.className)}>
                                    <FlexRender header={header} />
                                </TableHead>
                            ))}
                        </TableRow>
                    ))}
                </TableHeader>
                <TableBody className={tableBody}>
                    {rows.length === 0 && (
                        <TableRow className="hover:bg-transparent">
                            <TableCell colSpan={table.getVisibleLeafColumns().length} className={tableEmptyCell}>
                                Aucun élément ne correspond à « {query.trim()} ».
                            </TableCell>
                        </TableRow>
                    )}
                    {rows.map((row) => (
                        <TableRow key={row.id} className={tableRow}>
                            {row.getVisibleCells().map((cell) => (
                                <TableCell key={cell.id} className={cn(tableCell, cell.column.columnDef.meta?.className)}>
                                    <FlexRender cell={cell} />
                                </TableCell>
                            ))}
                        </TableRow>
                    ))}
                </TableBody>
            </Table>
            <div className={tableFooter}>
                <span>{total} {total > 1 ? "éléments" : "élément"} · Page {table.state.pagination.pageIndex + 1} / {Math.max(1, table.getPageCount())}</span>
                <div className="flex gap-1.5">
                    <Button variant="outline" className={tablePageButton} disabled={!table.getCanPreviousPage()} onClick={() => table.previousPage()}>Précédent</Button>
                    <Button variant="outline" className={tablePageButton} disabled={!table.getCanNextPage()} onClick={() => table.nextPage()}>Suivant</Button>
                </div>
            </div>
        </div>
    )
}
```
