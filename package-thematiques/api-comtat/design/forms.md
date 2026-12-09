# Formulaires

Annexe de `DESIGN.md`. Le formulaire vit dans une modale (`design/dialogs.md`). Modèle :
`features/core/folders/dialog/create.tsx`.

## Champs

Uniquement ceux de `components/core/fields/`, tous sur `FieldFrame` : libellé au-dessus, aide puis
erreur dessous, reliés par `aria-describedby`.

| Champ | Quand |
|---|---|
| `TextField`, `TextareaField`, `NumberField`, `DateField` | saisies simples (date au format `jj/mm/aaaa`, calendrier en option) |
| `CheckboxField` | oui / non (switch) |
| `SelectField` | liste courte (< ~10 choix) |
| `ComboboxField` | un choix dans une longue liste, avec recherche sans accents ni casse |
| `MultiComboboxField` | plusieurs choix, en étiquettes |
| `ListField` | lignes répétées |

Non contrôlés, lus à l'envoi par `readForm(form, schema)`, validés par `useSchemaValidation` (schéma zod
de `domains/`, messages identiques à ceux du backend). `noValidate` sur le `<form>`.

## Mise en page

- **Sous-parties** : `h3` (`text-[17px] font-semibold tracking-[-0.01em]`), description facultative
  `text-sm text-muted-foreground`, champs en `grid grid-cols-1 gap-5 sm:grid-cols-2` (`lg:grid-cols-3`
  en modale `xl`).
- Champ qui dépend d'un référentiel vide : bouton carré « + » à côté pour le créer sans quitter le
  formulaire (modale imbriquée).
- Formulaire en lecture seule (objet importé) : `<fieldset disabled className="contents">`.

## Erreurs

- Une erreur qui concerne un champ s'affiche **sous ce champ**, y compris un doublon renvoyé par le
  backend (« Ce matricule est déjà utilisé dans ce dossier. »).
- Une autre erreur d'envoi passe par `toast.error`.
- Le champ en erreur a la bordure rouge, son texte saisi garde sa couleur.

## Valeurs

Rien d'imposé au-delà du besoin : pas de `maxLength`, pas de placeholder décoratif. Valeurs par défaut
reprises (préférences, dernier calcul) dès que possible.
