
# Skills for reverse windev


```mermaid
flowchart TD
    SKILL[("SKILL - /reverse-windev")] 
    SKILL --> |"1"| SYNC["sync (agent)"]
    SYNC --> |"synchronise l'état d'avancement"| ETATMD[/"etat.md"/]

    SKILL --> |"1"| ANALYSE["analyse (agent)"]
    ANALYSE --> |"analyse pdf, code etc.."|REVERSEANALYSTE["fiche.md | code.md"]

    SKILL --> |"2"| CARTO["cartographe (agent)"]
    CARTO --> |"Création d'une cartographie des fonctionnalités"|REVERSECARTO["cartographie.md"]

    SKILL --> |"3"| DECOUPAGE["Découpage (agent)"]
    DECOUPAGE --> |"Découpage logique des fonctionnalités"|REVERSEDECOUPAGE["decoupage.md"]

    SKILL --> |"4"| REDACTEUR["Rédacteur (agent)"]
    REDACTEUR --> |"Rédaction d'une spec brute"|REVERSEREDACTEUR["lot/feature-**.md"]
    SKILL-->|"--observe"|OPTI["report optimisation"] 


    SKILLREVERSECADRAGE[("SKILL - /cadrer-reverse")] 
    SKILLREVERSECADRAGE --> |"tranche questions cross lots"|CADRAGE["cadrage.md"] 

    ETATMD -->RESULTAT["dossier résultat"]
    REVERSEREDACTEUR -->RESULTAT["dossier résultat"]
    REVERSECARTO -->RESULTAT["dossier résultat"]
    REVERSEDECOUPAGE -->RESULTAT["dossier résultat"]
    CADRAGE -->RESULTAT["dossier résultat"]

    RESULTAT --> SKILLFRAMELOT[("SKILL - /frame-lot")]
    SKILLFRAMELOT-->CREATELOTS["Création docs/lot (etat.md / recette.md /spec.md)"] 
    SKILLFRAMELOT-->MATTPOCOCKSPEC["/to-spec | /to-ticket"] 
    MATTPOCOCKSPEC-->|"création d'une spec + tickets avec intégration boilerplate comprise"|ISSUES["issues-github"] 
    SKILLFRAMELOT-->|"--observe"|OPTI["report optimisation"] 




    ISSUES --> SKILLIMPLEMENTLOT[("SKILL - /implement-lot")]
    SKILLIMPLEMENTLOT-->|"implementation (agent)"|SPECIMPLEMENTER("/spec-implementer")
    SKILLIMPLEMENTLOT-->|"matt-pocock (agent)"|CODEREVIEW("/code-review")
    SKILLIMPLEMENTLOT-->|"matt-pocock (agent)"|TDD("/tdd")
    SKILLIMPLEMENTLOT-->|"--express"|EXPRESS[/"minimal docs/lot (etat.md / recette.md)"/] 
    SKILLIMPLEMENTLOT-->|"--observe"|OPTI[/"report optimisation"/] 
```

