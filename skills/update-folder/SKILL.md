---
name: update-folder
description: Propage l'entité Folder modifiée au backend (DTO, service) et au formulaire du frontend.
argument-hint: "[--observe]"
disable-model-invocation: true
---

# Mettre à jour la notion Folder

Le projet est cloné d'un boilerplate : l'entité `Folder` est adaptée à chaque application, le reste du code doit la suivre. L'entité est la **source de vérité** ; tout le reste (DTO, service, schémas et formulaire du frontend) en est une **projection** que ce skill réaligne. On garde la structure existante : on adapte les fichiers en place, on ne crée un fichier que dans `src/frontend/components/core/fields/` (champ générique manquant).

Chemins depuis `src/` :

- Entité : `backend/src/domains/core/folder/folder.entity.ts` (classe `Folder`)
- Backend (dans `backend/src/domains/core/`) : `folder/dto/request-folder-dto.ts`, `folder/dto/response-folder-dto.ts`, `folder/folder.service.ts` (`create()` étale le payload, `update()` recopie chaque champ dans `row`), `folder/folder-import.ts` (import Excel des dossiers)
- Frontend : `frontend/domains/core/folder.ts`, `frontend/features/core/folders/atomics/fields.tsx`, `dialog/create.tsx`, `dialog/update.tsx`, `folders.server.ts`
- Champs génériques : `frontend/components/core/fields/` (`text`, `number`, `select`, `date`, `checkbox`, `textarea`, `list`), lus à l'envoi par `read-form.ts`
- Mise en page des modales : `frontend/components/core/dialog-layout.tsx` (deux colonnes, plein écran et défilement unique sur mobile)

## Annotations de l'entité

Chaque colonne de `Folder` porte une JSDoc qui dit au skill ce que le type TypeORM ne dit pas. C'est là que le skill **retient** tout ce que l'utilisateur lui apprend : une réponse donnée une fois est écrite en annotation et ne se redemande pas.

| Annotation | Sens |
|---|---|
| `@core` | Comportement propre au boilerplate (`label`, `is_hidden`, `status`, `owner_id`, `accesses`, `company_id`, `site_id`, `created_by`, `windev_code`, horodatages). Projection laissée telle quelle. |
| `@system` | Rempli par le serveur (date de calcul…) : présent dans la réponse, absent des corps de création/modification et du formulaire. |
| `@label <texte>` | Libellé du champ, base des messages zod (« <label> est obligatoire »). |
| `@feminine` | Accord des messages (« trop courte », « comprise entre »). |
| `@description <texte>` | Aide sous le champ, facultative. |
| `@group <titre>` | Section du formulaire. Sans `@group` : groupe principal. |
| `@options <route>` | Choix chargés depuis une route de référence (ex. `/references/<table>`). |
| `@range <min>..<max>` | Bornes d'un nombre (ou d'une clé de ligne : `@range rate=0..100`) ; `0..` = minimum seul. Un entier (`integer`) est aussi validé `.int()`. |
| `@unit <unité>` | Unité de saisie, reprise dans le libellé (« Taux (%) ») ; `%` = pourcentage saisi de 0 à 100, pas une fraction. |
| `@columns` | Colonne jsonb tableau : libellé de chaque clé du type de ligne, ex. `@columns category="Catégorie" amount="Montant (€)"`. |
| `@rows <v1> \| <v2> …` | Colonne jsonb tableau à **lignes figées** : une ligne par valeur, dans cet ordre, la première clé du type de ligne porte la valeur (union de littéraux) et n'est pas modifiable ; les autres clés sont obligatoires. Ni ajout ni retrait de ligne. |
| `@showIf <colonne>=<valeur>` | Champ affiché seulement sous cette condition, mais toujours monté et envoyé (la saisie survit au changement de condition). |
| `@general` | Couvert par la case front « paramètres généraux », si l'application en a une : cochée, le champ reste affiché mais désactivé avec la valeur de `GENERAL_PARAMETERS` (`domains/core/folder.ts`), envoyée par un champ caché ; décochée, il est saisissable, pré-rempli. Toute colonne `@general` figure dans `GENERAL_PARAMETERS`. |

Exemple :

```ts
/** @label Taux d'augmentation @unit % @range 0..100 @group Hypothèses */
@Column({ type: 'double precision' }) increase_rate: number;
```

## Correspondance des types

Une ligne par forme de colonne. « Obligatoire » = ni `nullable` ni `default` ; `nullable` → `.optional()` côté corps, `default` → `.default(<valeur>)` côté backend et pré-rempli côté formulaire.

| Colonne | zod backend (request) | zod frontend | Champ |
|---|---|---|---|
| `string` | `requiredText(label, { feminine })` / `optionalText` | `text(label, { feminine })` / `optionalText` | `TextField` |
| `number` | `z.number({ error })` + `@range` (`.int()` si entier) | idem | `NumberField` (saisie filtrée, virgule ou point ; aucune borne côté champ : `@range` ne va que dans le schéma) |
| `boolean` | `z.boolean().default(x)` | idem | `CheckboxField` (`tooltip` : explication au survol d'une icône à côté du libellé) |
| `Date` | `z.coerce.date()` | `z.iso.date({ error })` | `DateField` |
| union de littéraux | `z.enum([...])` | idem + constante `as const` et type exporté | `SelectField`, `options` = valeurs ; `*_LABELS` seulement si les valeurs sont des codes |
| `uuid` + `@options` | `z.uuid({ error })` | idem | `SelectField`, options chargées par une server action |
| `@ManyToMany` + `@options` (table de liaison) | `<nom>_ids: z.array(z.uuid()).min(1, { error })`, doublons retirés par `.transform` | `z.array(z.uuid()).min(1, { error })` | `MultiComboboxField`, `defaultValue={folder?.<nom>_ids}` ; réponse : ids seuls ; service : relation chargée à chaque lecture, écrite hors de `row` (`relation(...).add` / `addAndRemove`) |
| `jsonb` tableau d'objets | `z.array(z.object({...}))`, `.default([])` ou `.optional()` | idem | `ListField`, une `ListColumn` par clé du type de ligne |
| `jsonb` + `@rows` | idem, première clé en `z.enum([...])` | idem + constante des valeurs | `ListField fixedRows`, première colonne `type: "fixed"`, `defaultValue` = une ligne par valeur, reprise du dossier si elle y est |

Les messages zod sont des helpers (`percent`, `years`, `amount`… selon les besoins) écrits **à l'identique** côté backend et frontend : la copie est volontaire, le formulaire affiche les messages du frontend, le backend répond 400 sans détail.

La réponse (`ResponseFolderSchema` et `parsed()`) reprend **toutes** les colonnes de `Folder`, `@system` et `@core` compris, en suivant le type TypeScript (`Date` → `z.date()`, nullable → `.nullable()`).

## Étapes

### 1. Comparer

Lis la classe `Folder` et les projections actuelles (DTO request et response, schémas de `domains/core/folder.ts`, champs de `atomics/fields.tsx`). Dresse l'**écart** : pour chaque colonne, ajoutée / supprimée / type modifié / inchangée, avec sa catégorie (`@core`, `@system`, saisie), le zod prévu et le champ prévu. Une colonne supprimée emporte ses règles de formulaire, ses composants et ses `useState` dans les modales.

Premier passage sur une entité sans annotations : déduis-les. Une colonne absente du formulaire de création actuel est `@system` ou `@core` ; les libellés viennent des champs existants, ou se proposent pour les nouvelles colonnes.

Termine quand chaque colonne de `Folder` a sa ligne dans l'écart.

### 2. Auditer et interroger

Relis l'entité en **auditeur** et note chaque piège avec sa correction proposée :

- `@Column() x: number` sans `type` → `integer` en Postgres ; un taux, un montant décimal demande `type: 'double precision'`.
- Un `*_id` en `@Column()` texte : `@Column('uuid')`, et une relation `@ManyToOne` + `@JoinColumn` si la cible est une entité du projet.
- Une colonne `NOT NULL` sans `default` qui n'est pas saisie à la création (souvent `@system`) : `nullable: true` ou un `default`.
- Une colonne nullable typée `T | null` : TypeORM ne peut plus déduire le type (métadonnée `Object`), il faut un `type` explicite (`'integer'`, `'timestamp'`, `'jsonb'`…).
- Une relation entre classes (dans le fichier ou importée) : en ESM, la métadonnée de type lit la classe au chargement (« Cannot access 'X' before initialization »). Typer la propriété `Relation<X>`, avec `import { type Relation } from "typeorm"` (import de type obligatoire avec `isolatedModules`).
- Un `string` avec `default` dont les valeurs semblent fermées : proposer une union de littéraux.
- Une union de littéraux dont le type et le `default` divergent.

Puis cherche les **cas d'usage invisibles** et pose la question pour chacun :

- un `*_id` sans `@options` : d'où viennent les choix ?
- une union longue ou dont les valeurs sont des codes : faut-il des libellés ?
- un nombre : bornes, entier ou décimal, unité (pourcentage de 0 à 100 ou fraction) ?
- un tableau jsonb : lignes libres, ou **taxonomie fixe** (`@rows`) ? Une clé de ligne : texte libre ou liste fermée ?
- une valeur qui en déclenche d'autres (une option « spécifique » qui demande une saisie manuelle) : nouvelle colonne, affichage conditionnel (`@showIf`), obligatoire ou non sous condition ?
- des valeurs qui seront un jour pré-remplies par des préférences : regroupement sous une case « paramètres généraux » (`@general`) ?
- une contrainte métier (unicité, cohérence entre deux colonnes).

Présente en un seul message : l'écart, les annotations prévues, les pièges, les questions. Attends l'accord. Si une réponse est incomplète ou contradictoire (un nombre de lignes qui ne correspond pas aux valeurs données, des valeurs d'union non listées), redemande avant d'écrire. Termine quand l'utilisateur a validé l'écart et répondu à chaque question.

### 3. Écrire l'entité

Écris dans `Folder` les annotations validées et les réponses (en annotations), et les corrections d'entité acceptées, y compris les types exportés des lignes jsonb et des unions. Aucune autre modification de l'entité.

### 4. Backend

- `request-folder-dto.ts` : `FolderBodySchema` = colonnes saisies, via la table de correspondance ; `create` l'étend de `shared_with` (`@core`), `update` de son `extend` `@core` (`status`, `owner_id`, `access`).
- `response-folder-dto.ts` : `ResponseFolderSchema` et `parsed()` alignés sur toutes les colonnes.
- `folder.service.ts` : la `row` de `update()` liste exactement les colonnes saisies, plus les `@core` déjà présentes. Une colonne facultative s'écrit `body.x ?? null` : TypeORM ignore une valeur `undefined`, le champ vidé ne serait jamais enregistré.
- `folder-import.ts` : une cellule par colonne saisie dans `Cells`, au nom de la colonne (`cell.number()` pour un nombre, `cell.date()`, `cell.boolean()`, `cell.text()` pour le reste : texte, union, uuid) ; les colonnes obligatoires dans `columnsOf(Cells, [...])`. La ligne passe par `FolderBodySchema`, les règles de la saisie à la main. Un tableau jsonb s'aplatit en colonnes numérotées (`<colonne>_1_<clé>`), regroupées par la route des colonnes, et se relit en lignes avant le schéma.

### 5. Frontend

- `domains/core/folder.ts` : `CreateFolderSchema` aligné sur le DTO backend, constantes des unions (`as const`) et types, `*_LABELS` éventuels, `GENERAL_PARAMETERS` si des colonnes sont `@general`. Une règle de formulaire bâtie sur des colonnes supprimées part avec elles ; sans règle propre au formulaire, les modales valident directement avec `CreateFolderSchema`.
- `folders.server.ts` : une server action de lecture par route `@options`, sur le modèle de `getSoftwareUsers`. Cherche **tous** les endroits qui montent les modales (`grep -rn "FolderCreateDialog\|FolderUpdateDialog"` : layout, accueil, état vide, page du dossier…) : chaque page appelle l'action et passe les options en props jusqu'à la modale.
- `atomics/fields.tsx` : un composant par `@group` (`FolderMainFields` pour le groupe principal), assemblés par `FolderFieldGroups`. Chaque champ avec `name`, `label`, `defaultValue={folder?.x}` (ou la valeur de `default`), `error={errors.x}`, `required` si obligatoire ; jamais de placeholder, ni de nombre pré-rempli à 0 sans `default`. Un champ générique manquant, ou une capacité manquante d'un champ générique, se crée dans `components/core/fields/` sur le modèle existant ; un champ propre au dossier reste dans `fields.tsx`.
- Règles des champs non contrôlés (lus par `readForm`) :
  - `@showIf` : le champ reste monté dans un `<div hidden>` ; son erreur, invisible quand il est masqué, s'affiche sous le champ qui le déclenche.
  - Un champ `disabled` n'est pas envoyé par le formulaire : sa valeur passe par un `<input type="hidden">`.
  - Un `defaultValue` doit rester fixe après le premier rendu (sinon Base UI avertit) : passer une valeur d'ouverture, pas un état ; pour reprendre de nouvelles valeurs, remonter le bloc avec une `key`.
- `dialog/create.tsx` et `dialog/update.tsx` : tous les champs restent visibles, jamais d'onglets : les groupes s'empilent sous leur titre dans la première colonne (`FolderFieldGroups`), qui défile si besoin ; la seconde garde les options `@core` (visibilité, propriétaire, partage, statut). Les champs passent par `readForm` ; un `useState` ne survit que pour un interrupteur `@core` (`is_hidden`) ou un affichage conditionnel validé à l'étape 2. Sur mobile (`max-sm`), deux champs côte à côte s'empilent (`flex flex-col sm:flex-row`) ; ne pas toucher au défilement de `dialog-layout.tsx`.

### 6. Vérifier

Depuis `src/backend` et `src/frontend` : `npx tsc --noEmit -p . --incremental false` (`dist/` peut appartenir au conteneur, l'écriture du `tsbuildinfo` échoue sinon) et `npm run lint`. Si le lint du backend échoue faute de `oxlint-tsgolint`, lance `npx oxlint src/ test/` et signale-le. Corrige chaque erreur là où elle apparaît, y compris hors de la liste ci-dessus (tableaux, recherche, page du dossier, `test/app.e2e-spec.ts`) : on répare une utilisation cassée, on n'ajoute pas d'affichage des nouvelles colonnes.

Puis la base locale (`DB_SYNCHRONIZE=true` dans `backend/.env`). Le backend tourne d'ordinaire dans un conteneur Docker en mode watch (`docker ps`) : il recompile seul, lis `docker logs --since 2m <conteneur backend>` jusqu'à « Nest application successfully started » (sinon redémarre-le). Contrôle le schéma créé :

```sh
docker exec <DB_HOST> psql -U <DB_USER> -d <DB_NAME> -c "select column_name, data_type, is_nullable, column_default from information_schema.columns where table_name='folder' order by ordinal_position"
```

Si `synchronize` échoue sur des lignes existantes (colonne `NOT NULL` ajoutée…), demande l'accord puis vide les tables du dossier avec les valeurs de `backend/.env` :

```sh
docker exec <DB_HOST> psql -U <DB_USER> -d <DB_NAME> -c 'TRUNCATE folder, user_folder_access, user_folder_favorite CASCADE'
```

Termine quand `tsc` et le lint passent des deux côtés et que le backend démarre.

Avec `--observe`, lis ensuite `.claude/references/observateur.md` et suis-le pour `/update-folder`, dans ta session et non en sous-agent : tu sais déjà ce qui s'est passé à chaque étape. Tu y écris le bilan de consommation dans `.claude/reports/optimisation/`, sans le commiter. Sans `--observe`, passe directement au résumé.

Résume ensuite les fichiers modifiés et ce que l'utilisateur doit tester à la main : création puis modification d'un dossier, en largeur ordinateur et mobile. Avec `--observe`, ajoute la ligne : `Consommation : <total éq.>, surtout <étape la plus coûteuse> · piste : <meilleure piste> ([bilan](<lien>))`.
