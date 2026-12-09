# Backend : conventions

NestJS 12, TypeORM, Postgres, zod 4, en ESM (`"type": "module"`). Le domaine de référence est `src/domains/core/folder/` : en cas de doute, on reproduit ce qu'il fait.

## Anatomie d'un domaine

Le métier d'un logiciel se range dans `src/domains/<domaine>/`, à côté de `core/` (auth et dossiers).

```
src/domains/<domaine>/
├── <domaine>.entity.ts        entités TypeORM (plusieurs classes possibles)
├── <domaine>.module.ts        TypeOrmModule.forFeature([...]), contrôleur, service
├── <domaine>.controller.ts    routes : lit les claims, valide, appelle le service, projette la réponse
├── <domaine>.service.ts       règles métier, droits, accès à la base
├── <domaine>.errors.ts        une exception par erreur métier
├── <domaine>.service.spec.ts  tests unitaires (vitest), à côté du fichier testé
└── dto/
    ├── request-<domaine>-dto.ts   schémas zod des corps et des query
    └── response-<domaine>-dto.ts  schémas de réponse et fonctions de projection
```

## Ajouter un domaine : enregistrements

Trois enregistrements manuels, faciles à oublier, dans `src/app.module.ts` :

1. le module dans `imports` ;
2. chaque entité dans `entities` de `TypeOrmModule.forRootAsync` (sinon : « No metadata for X ») ;
3. le contrôleur dans `forRoutes(...)` de `AuthMiddleware`. C'est ce qui authentifie ses routes : un contrôleur absent de la liste répond 401 sur toute route qui lit `@Auth()`, et sert **sans authentification** toute route qui ne le lit pas.

Puis, côté front, chaque nouveau `code` d'erreur dans `MESSAGES_BY_CODE` de `src/frontend/domains/core/errors.ts`.

Terminé quand les trois enregistrements sont faits, que chaque `code` de `<domaine>.errors.ts` a son message dans le front, et que la vérification (plus bas) passe.

## Périmètre : site et utilisateur

Tout vient des claims du token (`AppTokenClaims`, `domains/core/auth/auth.types.ts`), lus par `@Auth() claims`. Il n'y a ni table `company` ni table `site` : `company_id` et `site_id` sont des colonnes `uuid` recopiées des claims, sans clé étrangère.

- À la création, `company_id`, `site_id` et `created_by` (= `claims.sub`) viennent des claims, jamais du corps de la requête.
- Toute lecture filtre sur `site_id: claims.site_id` (voir `FolderService.get` et `list`).
- Une ligne d'un autre site, ou invisible pour l'utilisateur, répond **404**, comme une ligne inexistante : on ne révèle pas son existence. Le 403 est réservé à une ligne visible sur laquelle l'action est interdite.
- `claims.is_software_admin` donne les droits d'administration du logiciel.
- `claims.mode` (`"r"` | `"rw"`) n'est appliqué nulle part, volontairement : aucune règle d'accès ne s'appuie dessus.

## Rattachement au dossier

Une entité métier appartient à un dossier : c'est le dossier qui porte le site et les droits, l'entité en hérite. Modèle : le domaine `employee` d'IDRABO.

```ts
// Clé étrangère : employee.folder_id -> folder.id
@ManyToOne(() => Folder, { onDelete: "CASCADE" })
@JoinColumn({ name: "folder_id", referencedColumnName: "id" })
folder: Relation<Folder>;
@Column('uuid') folder_id: string;
```

- Pas de `site_id` ni de `company_id` sur l'entité : ils sont sur le dossier.
- Une unicité métier se pose par dossier : `@Unique(["folder_id", "registration_number"])`.
- Routes imbriquées : `@Controller("folders/:folder_id/<notions>")`, avec `@Param("folder_id", ParseUUIDPipe) folderId`.
- Chaque méthode du service commence par `const folder = await this.folderService.get(claims, folderId)` : il lève `FolderNotFoundException` si le dossier est d'un autre site ou invisible pour l'utilisateur. Ensuite, toute lecture filtre sur `folder_id: folder.id` (`findOneBy({ id, folder_id: folder.id })`), et une ligne absente lève `<X>NotFoundException` (« n'existe pas, ou appartient à un autre dossier »).
- Le module du domaine importe `FolderModule`, qui doit exporter `FolderService` : `exports: [FolderService]` dans `folder.module.ts`, à ajouter s'il manque.

Exception : un référentiel partagé par les dossiers d'un site (listes de valeurs, barèmes) se rattache au site par `site_id` (`site_id: null` = référentiel standard, commun à tous les sites). Un cas qui ne rentre dans aucun des deux : demander à l'utilisateur.

## Entités

```ts
@Entity()
@Unique(["folder_id", "user_id"])              // dire en commentaire à quoi sert la contrainte
export class UserFolderFavorite {
    @PrimaryGeneratedColumn('uuid') id: string;

    // Clé étrangère : user_folder_favorite.folder_id -> folder.id
    @ManyToOne(() => Folder, { onDelete: "CASCADE" })
    @JoinColumn({ name: "folder_id", referencedColumnName: "id" })
    folder: Relation<Folder>;
    @Column('uuid') folder_id: string;
    ...
}
```

- Noms de colonnes en `snake_case`, clés primaires en `uuid`.
- Chaque clé étrangère porte un commentaire `table.colonne -> table_cible.colonne` et un `@JoinColumn` avec `referencedColumnName` explicite.
- Une relation entre classes se type `Relation<X>` (`import { type Relation } from "typeorm"`) : sans ça, en ESM, « Cannot access 'X' before initialization ».
- `@Column() x: number` donne un `integer` en Postgres : un taux ou un montant décimal demande `type: 'double precision'`.
- Une colonne nullable typée `T | null` exige un `type` explicite (`'integer'`, `'timestamp'`, `'jsonb'`…) : TypeORM ne sait plus le déduire.
- Un `*_id` qui pointe vers un id du service Auth (utilisateur, site) est un `@Column('uuid')` sans relation.
- `Folder` porte des annotations JSDoc (`@core`, `@label`…) lues par le skill `update-folder` : on modifie `Folder` par ce skill, pas à la main.

## Requête : DTO et validation

```ts
// dto/request-<domaine>-dto.ts
export const create = z.object({ label: requiredText("Le libellé"), note: optionalText });
export type CreateType = z.infer<typeof create>;
export const update = create.extend({ ... });
export type UpdateType = z.infer<typeof update>;
```

- Le contrôleur passe le schéma au décorateur : `@Body({ schema: ReqXDto.create }) body: ReqXDto.CreateType`, idem `@Query({ schema })`. C'est le `StandardSchemaValidationPipe` global d'`app.module.ts` qui l'exécute ; un corps invalide répond 400 sans détail.
- Un identifiant d'URL passe par `@Param('id', ParseUUIDPipe)`.
- Les helpers de texte (`requiredText`, `optionalText`) sont dans `src/utils/normalize.ts`. Les messages zod sont en français et recopiés **à l'identique** dans le schéma du front (`src/frontend/domains/...`), qui est celui qui les affiche. Chaque côté a sa copie, volontairement.
- Les DTO s'importent en espace de noms : `import * as ReqXDto from "./dto/request-x-dto.js"`.

## Réponse : projection explicite

Le contrôleur ne renvoie jamais une entité brute. Il passe par une fonction de `response-<domaine>-dto.ts` qui recopie chaque champ :

```ts
export const ResponseXSchema = z.object({ id: z.string(), label: z.string(), created_at: z.date() });
export type ResponseType = z.infer<typeof ResponseXSchema>;
export function parsed(x: X): ResponseType {
    return { id: x.id, label: x.label, created_at: x.created_at };
}
```

Une variante enrichie étend le schéma (`ResponseXSchema.extend({...})`) et réutilise `parsed()` (`parsedListed`, `parsedDetailed` dans `folder`).

## Service

- Un en-tête JSDoc sur la classe liste chaque méthode publique en une ligne (`{@link XService.create} ...`) puis les erreurs possibles ; chaque méthode porte ses `@param` et `@throws`.
- Plusieurs écritures liées passent par `this.xRepository.manager.transaction(async (manager) => { ... })`.
- Dans un `update()`, une colonne facultative s'écrit `body.x ?? null` : TypeORM ignore `undefined`, un champ vidé ne serait jamais enregistré.
- Les permissions se calculent dans le service (`canManage`, `getPermissions` de `FolderService`) et se renvoient au front prêtes à lire (`permissions: { can_manage }`) ; le front ne recalcule pas les droits.

## Erreurs métier

```ts
// <domaine>.errors.ts
/** 404 X_NOT_FOUND : la ligne n'existe pas, ou l'utilisateur ne peut pas la voir. */
export class XNotFoundException extends NotFoundException {
    constructor() {
        super(errorBody(HttpStatus.NOT_FOUND, "Not Found", "X_NOT_FOUND", "X not found"));
    }
}
```

- Le corps suit `errorBody` (`src/utils/error-body.ts`) : `code` stable en `MAJUSCULES_SOULIGNÉES`, préfixé par le domaine ; `message` en anglais, pour les logs.
- Le texte affiché à l'utilisateur vit dans le front (`MESSAGES_BY_CODE`), pas ici.
- La JSDoc de la classe dit le status, le code et quand elle est levée.

## Appels au service Auth

L'annuaire (utilisateurs ayant une licence) passe par l'API Auth, avec le token de l'utilisateur (`@Token() token`). On réutilise `AuthService` (exporté par `AuthModule`, à importer dans le module du domaine). Un nouvel appel suit `AuthService.listSoftwareUsers` : erreur réseau ou status hors 2xx → `AuthApiUnavailableException` (502 `AUTH_API_UNAVAILABLE`), que le front sait afficher.

## Fichiers (S3)

`StorageService` (`src/domains/storage/`) est global : on l'injecte directement, sans importer son module. Il expose `client` (S3Client) et `bucket`.

## Code

- Imports relatifs suffixés `.js` (ESM), y compris vers un `.ts`.
- `import type` pour un import qui n'est qu'un type (`isolatedModules`).
- Variable d'environnement obligatoire : `requireEnv('X')` (`src/utils/env.ts`), lue au démarrage du module (`forRootAsync`, constructeur), pas à l'import du fichier.
- Commentaires et JSDoc en français ; ils disent le pourquoi (contrainte, cas limite), pas ce que la ligne fait.
- Lint : `typescript/no-floating-promises` est en erreur, toute promesse est `await`ée.

## Schéma de la base

En local, `DB_SYNCHRONIZE=true` : TypeORM aligne le schéma au démarrage. En préprod, `false`, et aucune migration TypeORM n'est encore en place : signaler à l'utilisateur tout changement de schéma qui devra être appliqué en préprod, plutôt que d'introduire un mécanisme de migration de soi-même.

Si `synchronize` échoue sur des lignes existantes (colonne `NOT NULL` ajoutée), demander l'accord avant de vider des tables.

## Vérification

Depuis `src/backend` :

```sh
npx tsc --noEmit -p . --incremental false   # dist/ peut appartenir au conteneur
npm run lint                                # sans oxlint-tsgolint : npx oxlint src/ test/
npm test                                    # *.spec.ts ; npm run test:e2e demande la base et S3
```

Le backend tourne d'ordinaire dans le conteneur `ac_<PROJECT_NAME>_backend`, en mode watch : `docker logs --since 2m <conteneur>` doit afficher « Nest application successfully started ».
