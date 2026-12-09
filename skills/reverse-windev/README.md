# reverse-windev : commandes

Aide pour l'utilisateur. Le skill ne lit pas ce fichier.

Chaque commande commence par la **synchronisation** : les nouveaux exports sont rangés dans `sources/`, `etat.md` est remis en miroir du disque, et les objets dont les sources ont changé repassent à ⬜.

| Commande | Ce qu'elle fait | Enchaîne ensuite ? |
|---|---|---|
| `/reverse-windev` | Reprend où en est `etat.md` (phase dans son en-tête) : finit l'analyse, cartographie, puis **s'arrête** pour faire valider le découpage. Une fois le découpage validé, rédige les lots | oui, jusqu'à la validation du découpage, puis jusqu'à la fin |
| `/reverse-windev sync` | Synchronise seulement et donne le rapport (avancement, objets à exporter) | non |
| `/reverse-windev analyse` | Analyse tous les objets à ⬜ et 🔄 | non |
| `/reverse-windev analyse <catégorie>/<NOM> …` | Analyse ces objets, même déjà faits : leurs fiches sont refaites | non |
| `/reverse-windev carto` | Refait la cartographie (`resultat/` hors `lots/`, `GLOSSARY.md`). Le découpage repasse à valider | non |
| `/reverse-windev decoupage` | Présente le découpage en fonctionnalités et l'ajuste avec toi jusqu'à ton accord | non |
| `/reverse-windev redaction` | Rédige tous les lots à ⬜ et 🔄 (il faut un découpage validé) | non |
| `/reverse-windev redaction feature-<nom> …` | Rédige ces lots, même déjà rédigés | non |
| `… --observe` | S'ajoute à n'importe quelle commande : écrit en fin de lancement un bilan de consommation (coût par agent et par objet, pistes d'optimisation) dans `.claude/reports/optimisation/<date>-reverse-<phase>.md` | — |

## Exemples

```
# Premier lancement, ou reprise après une interruption
/reverse-windev

# Je viens de déposer de nouveaux exports : où en est-on ?
/reverse-windev sync

# Tester les modèles sur un petit périmètre avant de tout lancer
/reverse-windev analyse schemas/CLIENT schemas/FAMILLE fenetres/CLIENT_FICHE

# Même chose, avec le bilan de consommation pour voir où partent les tokens
/reverse-windev analyse schemas/PAYS fenetres/FAMILLE_FICHE --observe

# Bilan du dernier lancement, sans l'avoir demandé au départ (depuis n'importe quelle session)
suis .claude/references/observateur.md pour /reverse-windev

# J'ai refait l'export de deux fenêtres : refaire leurs fiches, puis la cartographie
/reverse-windev analyse fenetres/FACTURE_FICHE fenetres/FACTURE_LISTE
/reverse-windev carto
/reverse-windev decoupage

# Le découpage est validé, je veux d'abord un seul lot pour l'essayer
/reverse-windev redaction feature-clients

# Passer le lot à la suite
/frame-lot --reverse docs/reverse/resultat/lots/feature-clients.md
/implement-lot docs/lots/feature-clients
```

## Où regarder

- `docs/reverse/resultat/etat.md` : l'avancement, les objets à exporter depuis WinDev, et les décisions prises par l'orchestrateur sur les sources (en remarque sous l'objet).
- `docs/reverse/resultat/decoupage.md` : les fonctionnalités et l'ordre des lots.
- `docs/reverse/resultat/questions.md` : toutes les questions ouvertes, regroupées par fonctionnalité.

## Code mort

L'application garde des reliques : objets que rien n'ouvre, appels commentés. Le reverse les décrit et les signale (ligne `Code mort :` dans les fiches), la cartographie les range dans « Code mort » de `decoupage.md` d'après `atteignable.sh`, et aucun lot n'en est rédigé. Tu peux en repêcher un à la validation du découpage.

Pour voir l'atteignabilité à tout moment : `.claude/skills/reverse-windev/atteignable.sh` (depuis la ligne `Point d'entrée` d'`etat.md` par défaut, ou `atteignable.sh fenetres/<NOM> …`).

Un objet listé dans « À exporter » qui n'existe pas dans le projet WinDev : dis-le à l'orchestrateur (« SELCLIENT n'existe pas dans le projet »), sa ligne passe à ➖ absent du projet.
