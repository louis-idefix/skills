# Modales, panneaux latéraux, confirmation de suppression

Annexe de `DESIGN.md`.

## Grande modale

`components/core/dialog-layout.tsx`, pour tout formulaire, calcul, import, résultat ou référentiel.
Modèle complet : `features/core/folders/dialog/create.tsx` (formulaire qui porte la hauteur, colonnes
qui défilent, pied toujours visible).

| Taille | Largeur | Pour |
|---|---|---|
| `sm` | 560 px | formulaire court (≤ 6 champs), préférences |
| `md` | 800 px | formulaire moyen, import, référentiel en lecture |
| `lg` | 1024 px | formulaire long à deux colonnes de champs |
| `xl` (défaut) | 1240 px | calcul, résultat, grille, gestion d'un référentiel, objet riche à deux colonnes |

- **En-tête** `CustomDialogHeader` (`bg-brand`) : titre (« Nouveau X », « Modifier le X », « Détail du
  calcul ») et une phrase qui dit quoi faire.
- **Corps** : une `CustomDialogColumn muted` (dans `<div className="min-h-0 flex-1 overflow-y-auto">`
  si le formulaire est long), ou deux colonnes numérotées `CustomDialogColumns` + `CustomDialogColumn
  step={1} title description` quand l'objet a deux temps (informations / options). Carte interne :
  `rounded-[14px] border border-border bg-card p-4`.
- **Pied** `CustomDialogFooter`, toujours visible, `justify-between` : à gauche une phrase
  d'information `text-[13px] text-subtle max-sm:hidden` (facultative), à droite `Annuler` / `Fermer`
  puis les actions, la principale **en dernier**. Plusieurs actions : `Fermer` · secondaire(s) en
  `outline` · principale.
- Le trigger est passé par le parent (`trigger: ReactElement`) : la même modale s'ouvre d'un bouton de
  page, d'un « + » de sidebar ou d'un état vide.
- Fermer la modale efface ses erreurs et ses états ; elle ne se ferme pas pendant un envoi.
- Mobile : plein écran automatiquement.
- Modale ouverte depuis une modale : `forceOverlay` sur le contenu et `event.stopPropagation()` sur
  l'envoi du formulaire imbriqué.

## Confirmation de suppression

Petite modale, la seule qui n'utilise pas `CustomDialog*`. Un seul composant `DeleteConfirmation` par
application, réutilisé partout, rangé dans `components/core/` :

```tsx
<DialogContent showCloseButton={false} forceOverlay initialFocus={cancelButton}
  className="overflow-hidden border-t-4 border-destructive shadow-modal">
  <DialogHeader>
    <span className="grid size-10 place-items-center rounded-full bg-destructive-foreground text-destructive">
      <TriangleAlert className="size-5" aria-hidden />
    </span>
    <DialogTitle>Supprimer {sujet} ?</DialogTitle>
    <DialogDescription>Cette suppression est définitive. {conséquence}</DialogDescription>
  </DialogHeader>
  <DialogFooter>
    <DialogClose render={<Button ref={cancelButton} type="button" variant="outline" disabled={deleting} data-testid="delete-cancel" />}>Annuler</DialogClose>
    <Button type="button" variant="destructive" className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
      disabled={deleting} onClick={confirm} data-testid="delete-confirm">{deleting ? "Suppression..." : "Supprimer"}</Button>
  </DialogFooter>
</DialogContent>
```

- Sujet nommé par ce que l'utilisateur reconnaît (`le salarié « 0042 · Dupont Jean »`, `le calcul
  arrêté au 31/12/2026`).
- Conséquence concrète (« Son matricule pourra être réutilisé dans ce dossier. », « 3 salariés seront
  détachés de cet établissement. »).
- Focus initial sur « Annuler ». Pas de toast de succès : la ligne disparaît. Échec : `toast.error`.

## Panneau latéral (Sheet)

`components/core/sheet-layout.tsx` : `CustomSheetContent` + `CustomSheetHeader` (en-tête `bg-brand`,
champ de recherche possible en `children`). Référence : `features/core/folders/sheet/share-sheet.tsx`.

- Usage : choisir des éléments d'une liste annexe **depuis un formulaire ouvert** ; le choix revient au
  formulaire et s'enregistre avec lui.
- Corps `flex min-h-0 flex-1 flex-col gap-5 overflow-y-auto px-5 py-4` ; pied `SheetFooter
  className="border-t border-muted bg-card px-5"` avec un seul bouton principal « Valider ».
- Le déclencheur ressemble à un champ : `h-11 w-full justify-between rounded-[10px] bg-card px-3.5
  font-normal`, résumé du choix (« 2 conventions ») et « Choisir » en `text-[13px] font-semibold
  text-primary`.
