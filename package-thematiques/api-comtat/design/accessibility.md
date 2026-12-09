# Accessibilité

Annexe de `DESIGN.md`.

- Chaque modale a un `DialogTitle` et un `DialogDescription` (portés par `CustomDialogHeader`).
- Chaque champ a un libellé relié (géré par `FieldFrame`) ; aide et erreur liées par `aria-describedby`.
- Tout bouton sans texte visible a un `aria-label` qui nomme l'objet (« Modifier le salarié 0042 »,
  « Importer des salariés ») ; une icône décorative a `aria-hidden`.
- Filtres et bascules : `aria-pressed` ; tri : `aria-sort` ; section : `aria-labelledby` vers son `h2`.
- Indicateurs qui changent seuls (enregistrement, chargement) : `aria-live="polite"` / `role="status"`.
- Focus visible partout : anneau `ring` des composants ; sur un élément maison `outline-none
  focus-visible:ring-3 focus-visible:ring-ring/50`. Confirmation destructive : focus initial sur
  « Annuler ».
- Tout est faisable au clavier (palette, grilles : Entrée / Échap). Animations continues en
  `motion-safe:`.
- Contrastes assurés par les tokens dans les deux thèmes : ne pas descendre sous les opacités de texte
  déjà utilisées.
