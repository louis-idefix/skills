# États, retours à l'utilisateur, textes et libellés

Annexe de `DESIGN.md`.

## États et retours

| Situation | Ce que voit l'utilisateur |
|---|---|
| Premier chargement de l'application | `app/loading.tsx` (après 200 ms) |
| Chargement d'une partie de page | `<Suspense>` + squelette `Skeleton` au gabarit du contenu, en-tête déjà affiché, `aria-busy="true"` (référence : `features/core/folders/atomics/skeleton.tsx`) |
| Chargement dans une modale | texte « Chargement... » à la place du bloc |
| Échec de chargement d'une page | `app/(app)/error.tsx` : « Un problème est survenu », `Alert` destructive qui dit quoi faire, « Réessayer » |
| Échec de chargement dans une modale | `<p className="text-sm text-destructive">` à la place du bloc |
| Ressource absente ou d'un autre site | 404 (`notFound()`) |
| Action en cours | bouton `disabled`, libellé « Verbe... » |
| Action réussie qui ferme une modale | `toast.success` court au participe passé (« Salarié créé ») |
| Action réussie visible sur place (suppression, suivi) | pas de toast ; retrait réversible : toast avec action « Annuler » |
| Erreur liée à un champ | message sous le champ |
| Autre erreur d'action | `toast.error(result.error)` (message du backend via `MESSAGES_BY_CODE`) |
| Erreur réseau / inattendue | « Erreur serveur, réessayez plus tard » |
| Avertissement qui n'empêche pas d'avancer | `Alert` « À vérifier » ou badge « À compléter » |
| Résultat périmé | `Alert` « Résultat plus à jour » + action principale désactivée |
| Liste vide | phrase qui dit quoi faire (section) ; `Empty` avec bouton d'action pour la liste principale de l'accueil (`features/core/folders/folders-view.tsx`) |
| Choix immédiat (suivre, switch) | état optimiste (`useOptimistic`), annulé tout seul si l'API refuse |
| Service externe indisponible (annuaire) | partie concernée désactivée, « Indisponible pour l'instant » |

## Enregistrement automatique (grilles)

Envoi 1 s après la dernière modification, indicateur d'état `aria-live="polite"` :

| État | Texte | Icône |
|---|---|---|
| en attente | « Modifications en attente » | `Clock` `text-muted-foreground` |
| en cours | « Enregistrement… » | `LoaderCircle` `animate-spin` |
| enregistré (3 s) | « Enregistré » | `Check` `text-success` |
| échec | « Échec de l'enregistrement : {message} » + « Réessayer » | `CircleAlert` `text-destructive` |

Version complète en tête de grille, icône seule (message en `title`) sur une ligne. On ne traite pas les
courses de quelques millisecondes (requêtes concurrentes, réouverture pendant un envoi).

## Textes

- **Français**, vouvoiement, phrases courtes. L'écran dit **ce que l'utilisateur doit faire et ce qui
  va se passer**, dans ses mots : jamais de nom de colonne, de code technique ou de règle de format (le
  contrat d'un fichier d'import va dans la doc et dans « Colonnes attendues »).
- Une aide de modale ou une description tient en **une ou deux phrases**.
- Un état vide dit quoi faire ensuite (« Créez le premier pour commencer. »).
- Un objet est nommé tel que l'utilisateur le reconnaît (libellé, « code · nom »), jamais par son
  identifiant technique.

## Libellés d'action

Toujours sur ce modèle :

| Moment | Création | Modification | Suppression | Import | Calcul |
|---|---|---|---|---|---|
| Ouverture | « Ajouter un X » / « Nouveau X » | icône `Pencil` | icône `Trash2` | icône `Upload` | « Nouveau calcul » |
| Titre de modale | « Nouveau X » | « Modifier le X » | « Supprimer le X « … » ? » | « Importer des X » | « Nouveau calcul » |
| Validation | « Créer le X » | « Enregistrer » | « Supprimer » | « Importer » | « Calculer » puis « Enregistrer » |
| Pendant l'action | « Création... » | « Enregistrement... » | « Suppression... » | « Import... » | « Calcul... » |
| Toast de succès | « X créé » | « X modifié » | — | « N X importés » | « Calcul enregistré » |

- « Ajouter un X » quand on remplit une fiche dans une section ; « Nouveau X » pour un objet de premier
  rang (dossier) ou un traitement (calcul).
- Fermer sans enregistrer : « Annuler » ; fermer une modale de consultation : « Fermer ».

## Ponctuation et formats

- **Points de suspension** : `...` dans les libellés de boutons en cours ; `…` dans les textes d'état et
  les placeholders (« Enregistrement… » de l'auto-save, « Nom du dossier… »).
- **Pluriels** gérés (« 1 salarié » / « 3 salariés ») ; nombres en chiffres.
- **Guillemets** français avec espaces : « valeur ».
- **Dates** `jj/mm/aaaa` (`formatDate`), saisie au même format. **Montants** en euros (`2 450 €`) ;
  **taux** `12,5 %`.
- Apostrophe dans le JSX : `&apos;`.
