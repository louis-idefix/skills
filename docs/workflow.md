# Workflow : d'un lot à son implémentation

```mermaid
flowchart TD
    U1(["👤 Utilisateur écrit un lot<br/>retours ou features"]) --> SPECS[/"specs.md"/]

    subgraph CADRER["1 · Cadrer : /frame-lot"]
        F["frame-lot"]
        F -. lit .-> TS["to-spec"]
        F -. lit .-> TT["to-tickets"]
        F -. si Folder .-> UF1["update-folder"]
        F <-->|"questions / réponses"| U2(["👤"])
    end

    SPECS --> F
    F -->|"publie specs + tickets<br/>label, sous-issues, dépendances"| GH[("GitHub Issues")]
    F --> ETAT[/"etat.md · pour tous"/]
    F --> REC[/"recette.md · pour l'utilisateur"/]
    F -->|"si core ou générique"| BP[/"boilerplate.md · global"/]

    subgraph IMPL["2 · Implémenter : /implement-lot"]
        O["Orchestrateur<br/>calcule la frontière"]
        O -->|"1 spec = 1 agent neuf<br/>worktree, ≤ 3 en parallèle"| A["spec-implementer"]
        A -. suit .-> I["implement"]
        I -. TDD .-> TDD["tdd"]
        A -. diagnostic .-> DB["diagnosing-bugs"]
        A -. si Folder .-> UF2["update-folder"]
        A -. tests, une commande .-> TSH["tests.sh"]
        A -. classeurs .-> XL["xlsx.sh"]
        A -->|"compte rendu"| O
        O -->|"fusionne"| BR[("branche lot/label")]
        O -->|"frontière vide"| CR["code-review"]
        O -.->|"boucle"| O
        O -->|"--observe"| OBS["observateur.md<br/>observateur.sh"]
    end

    BR -->|"fin de cycle : fusion --no-ff"| DEP[("branche de départ · dev")]
    OBS --> OPT[/"reports/optimisation/date-label-specs.md"/]

    GH --> O
    ETAT --> O
    O -->|"ferme les tickets"| GH
    O -->|"✅ ❓ remarques"| ETAT
    O -->|"ajuste"| REC
    O -->|"remarques"| BP

    subgraph VALIDER["3 · Valider : utilisateur"]
        V1(["👤 passe la recette ✅ ❌"])
        V2(["👤 choisit les pistes d'optimisation"])
        V3(["👤 reporte dans le boilerplate"])
    end

    REC --> V1
    OPT --> V2
    BP --> V3
    V2 -.->|"skills et agents ajustés"| IMPL
    V1 -.->|"bugs trouvés = nouveau lot"| U1
```

Légende : trait plein = produit ou écrit ; pointillé = lit ou s'appuie sur ; 👤 = action de l'utilisateur.

## Lexique

| Élément | Rôle | Fichier |
|---|---|---|
| Lot | Points numérotés écrits par l'utilisateur, `retour-<date>` ou `feature-<nom>` ; définit les fichiers, les cases et qui écrit quoi | [lot.md](lot.md) |
| `specs.md` | Le lot lui-même, enrichi des questions et réponses | [docs/lots/](../../docs/lots/) |
| `etat.md` | Avancement des tickets du lot, pour tout le monde | [docs/lots/](../../docs/lots/) |
| `recette.md` | Parcours à passer à la main par l'utilisateur | [docs/lots/](../../docs/lots/) |
| `boilerplate.md` | Remontées vers le boilerplate, tous lots confondus | [docs/lots/boilerplate.md](../../docs/lots/boilerplate.md) |
| frame-lot | Transforme un lot en specs et tickets publiés, écrit les fichiers du lot | [frame-lot/SKILL.md](../skills/frame-lot/SKILL.md) |
| implement-lot | Orchestrateur : frontière, agents, fusion, fichiers du lot, revue | [implement-lot/SKILL.md](../skills/implement-lot/SKILL.md) |
| spec-implementer | Agent qui enchaîne les tickets d'une spec et rend un compte rendu | [../agents/spec-implementer.md](../agents/spec-implementer.md) |
| update-folder | Propage l'entité `Folder` au backend et au formulaire | [update-folder/SKILL.md](../skills/update-folder/SKILL.md) |
| observateur | Bilan de consommation d'un lancement, comparé au précédent ; lu par `implement-lot --observe` ou à la demande | [implement-lot/observateur.md](../skills/implement-lot/observateur.md) |
| `observateur.sh` | Chiffres de l'observateur, tirés des transcripts : tokens, durées, appels par agent | [implement-lot/observateur.sh](../skills/implement-lot/observateur.sh) |
| Bilans d'optimisation | Un fichier par lancement observé ; l'utilisateur choisit les pistes à appliquer | [../reports/optimisation/](../reports/optimisation/) |
| `tests.sh` | Tests et typecheck en une commande, depuis le dépôt ou un worktree : front, back, e2e sur base jetable | [../scripts/tests.sh](../scripts/tests.sh) |
| `xlsx.sh` | Affiche un classeur xlsx en texte (fichiers d'essai d'import) | [../scripts/xlsx.sh](../scripts/xlsx.sh) |
| to-spec, to-tickets, implement | Skills mattpocock lus comme modèles | `~/.claude/plugins/marketplaces/mattpocock/skills/engineering/` |
| tdd, diagnosing-bugs, code-review | Skills mattpocock appelés directement | plugin `mattpocock-skills` |
| GitHub Issues | Specs et tickets ; fait foi sur l'état | [docs/agents/issue-tracker.md](../../docs/agents/issue-tracker.md) |
| Branche `lot/<label>` | Branche d'intégration du lot, avec son worktree `../<dépôt>-<label>`. Fusionnée en `--no-ff` dans la branche de départ à chaque fin de cycle, gardée d'un lancement à l'autre, supprimée quand le lot n'a plus de ticket ouvert | — |
| Règles du projet | Code simple, design existant, vocabulaire, décisions | [CLAUDE.md](../../CLAUDE.md), [GLOSSARY.md](../../GLOSSARY.md), [docs/adr/](../../docs/adr/) |

## Modèles

Un agent fixe son modèle et son effort dans son en-tête (`model`, `effort`). Pour un skill, la clé `model` n'est pas appliquée : le lancement de `/implement-lot` du 2026-11-20, marqué `model: sonnet`, a tourné entièrement sur opus. Un skill tourne donc sur le modèle de la session (`/model` avant de le lancer). Les valeurs des skills ci-dessous sont l'intention, pas ce qui s'exécute.

| Élément | Modèle | Effort | Pourquoi |
|---|---|---|---|
| frame-lot | opus | high | Cadrage : questions, arbitrages, découpage en tickets |
| implement-lot | opus | medium | Orchestration ; opus car code-review tourne dans son contexte |
| spec-implementer | opus | medium | Code : respect implicite du design et des conventions existantes |
| update-folder | sonnet | low | Projection mécanique de l'entité |
| observateur | hérité | hérité | Fichier lu par implement-lot ; tourne dans la session de l'orchestrateur, qui sait ce qui s'est passé ; les chiffres viennent d'`observateur.sh` |
| tdd, diagnosing-bugs, code-review | hérité | hérité | Skills du plugin : tournent sur le modèle de l'appelant, donc code-review sur opus via implement-lot |

## Consommation

Ce qui coûte, c'est surtout le contexte relu à chaque requête : on réduit ce qui entre dans le contexte, plutôt que de le compacter.

- **`/clear` avant chaque `/implement-lot`** : l'orchestrateur est la session elle-même et garderait tout le lancement précédent. Les sous-agents, eux, partent toujours de zéro. L'état du lot est dans GitHub, `etat.md` et git, pas dans la conversation.
- **Un agent par spec**, même quand un ticket travaille sur une autre couche : un agent de plus coûte autant que le contexte qu'il ferait gagner (décidé le 2026-11-23).
- **Sorties courtes** : tests par `tests.sh`, classeurs par `xlsx.sh`, `etat.md` lu par sa section, fichiers de plus de 150 lignes lus par plages.
- **Tickets légers avant les lourds** dans une spec, à dépendances égales : `frame-lot` les publie dans cet ordre.

Commandes à taper pour chaque action : [commandes.md](commandes.md).
