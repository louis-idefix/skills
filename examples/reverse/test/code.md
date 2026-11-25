# BENEF_FEN : code par événement

Code reconstitué à partir de :

- [sources/export-windev.pdf](sources/export-windev.pdf) (lu par son texte `export-windev.txt`) : tous les événements avec leur titre (« Clic sur … », « Entrée dans … », « Initialisation de Table_BENEF »…). Les déclarations globales y sont **tronquées** après la déclaration de `Valrech`.
- [sources/code-brut.md](sources/code-brut.md) : **partiel**, ne contient que les déclarations globales, complètes.

Aucun rattachement n'est déduit : chaque bloc porte son titre d'événement dans l'export. Les événements absents de cette page ne contiennent pas de code.

---

## Fenêtre BENEF_FEN

### Déclarations globales (initialisation)

Texte de `code-brut.md` (l'export s'arrête après `Valrech`).

```windev
procédure BENEF(Gcas,Gok)

// Pour compatibilité 5.5
MoiMême..Visible=Vrai

global
CleParcours		est une chaîne		// Nom de la clé de parcours
Valrech			est une chaîne		// Valeur de recherche
Gcrebe			est un booléen
Gbecle			est un entier  

ListeAjoute("PROFES",Complète("Tous",50)+TAB+0)
XTB("PROFES","PROFESSION",0,"premier")
tantque pas HEnDehors()
	ListeAjoute("PROFES",PR.PROFESSION+TAB+PR.CODPROF)
	XTB("PROFES","profession",0,"suivant")
fin
PROFES=1

ListeAjoute("typper"," "+gImage("homme-.bmp")) 	//personne physique

si Gcas=2 alors
	SELECTION..Etat=Actif; SELECTION..Visible=Vrai
	Table_BENEF..DoubleClic="SELECTION"
	SUPPRIME..Visible=Faux
sinon
	SELECTION..Visible=Faux
fin
CleParcours="RAIS"					// Clé de parcours par défaut
RepriseSaisie(Table_BENEF)				// Se place sur la table
```

### Fermeture

```windev
HDésactiveFiltre("BENEF")
```

---

## Champs

### BDISRECH : entrée

```windev
si CleParcours<>"ADR4B" alors
    CleParcours="ADR4B"
    Valrech    =""
    TableAffiche("Table_BENEF",taDébut)
fin
```

### BDISRECH : sortie

```windev
BDISRECH=""
```

### BDISRECH : à chaque modification

```windev
Valrech=BDISRECH
TableAffiche("Table_BENEF",taDébut)
```

### CPRECH : entrée

```windev
si CleParcours<>"ADR4A" alors
    CleParcours="ADR4A"
    Valrech    =""
    TableAffiche("Table_BENEF",taDébut)
fin
```

### CPRECH : sortie

```windev
CPRECH=""
```

### CPRECH : à chaque modification

```windev
Valrech=CPRECH
TableAffiche("Table_BENEF",taDébut)
```

### PROFES : sélection d'une ligne

```windev
TableAffiche("Table_BENEF",taDébut)
```

### RAISRECH : entrée

```windev
si CleParcours<>"RAIS" alors
    CleParcours="RAIS"
    Valrech    =""
    TableAffiche("Table_BENEF",taDébut)
fin
```

### RAISRECH : sortie

```windev
RAISRECH=""
```

### RAISRECH : à chaque modification

```windev
Valrech=RAISRECH
TableAffiche("Table_BENEF",taDébut)
```

### Table_BENEF : initialisation, et lecture du premier enregistrement (code identique)

Les deux événements « Initialisation de Table_BENEF » et « Lecture premier enregistrement de Table_BENEF » portent exactement ce code.

```windev
HDésactiveFiltre("BENEF")
Wcondition   est une chaîne
Wcodprof est un entier
si PROFES<>1 alors
    Wcodprof = Val(ExtraitChaîne(PROFES[PROFES],2))
    Wcondition    = ""
    Wcondition    = "CODPROF="+Wcodprof
    si CleParcours="RAIS" et SansEspace(RAISRECH)<>"" alors
         Wcondition="rais]='"+Remplace(RAISRECH,"'","\'")+"'"
         Wcondition+=" et CODPROF="+Wcodprof
    fin
    si CleParcours="ADR4A" et SansEspace(CPRECH)<>"" alors
         Wcondition="adr4a='"+Remplace(CPRECH,"'","\'")+"'"
         Wcondition+=" et CODPROF="+Wcodprof
    fin
    si CleParcours="ADR4B" et SansEspace(BDISRECH)<>"" alors
        Wcondition="adr4b]='"+Remplace(BDISRECH,"'","\'")+"'"
        Wcondition+=" et CODPROF="+Wcodprof
    fin
    si HFiltre("BENEF",CleParcours,Caract(0),Caract(255),Wcondition)="" alors
        Beep
        Info("Pas de sélection sur ce critère profession")
        PROFES=1
    fin
    XTB("BENEF",CleParcours,Valrech,"premier")
sinon
    XTB("BENEF",CleParcours,Valrech,"recherche")
fin
```

### Table_BENEF : fin d'initialisation

```windev
si Table_BENEF..Vide alors
    MODIFIER..Etat=Grisé; MODIFIER..Visible=Vrai
    si Gcas<>2 alors SUPPRIME..Etat=Grisé; SUPPRIME..Visible=Vrai
sinon
    MODIFIER..Etat=Actif; MODIFIER..Visible=Vrai
    si Gcas<>2 alors SUPPRIME..Etat=Actif; SUPPRIME..Visible=Vrai
fin
```

### Table_BENEF : lecture de l'enregistrement précédent

```windev
XTB("BENEF",CleParcours,0,"precedent")
```

### Table_BENEF : lecture de l'enregistrement suivant

```windev
XTB("BENEF",CleParcours,0,"suivant")
```

### Table_BENEF : lecture du dernier enregistrement

```windev
XTB("BENEF",CleParcours,0,"dernier")
```

---

## Boutons

### AIDE : clic

```windev
WHelp(GFichier_aide)
```

### FERMER : clic

```windev
Gok=Faux
Ferme
```

### MODIFIER : clic

```windev
Gcrebe=Faux
Ouvre(BENEF1,2,Gcrebe)
si Gcrebe alors
    TableAffiche("Table_BENEF",taCourantBandeau)
fin
```

### NOUVEAU : clic

```windev
Gcrebe=Faux
Ouvre(BENEF1,1,Gcrebe)
si Gcrebe=Vrai alors
    CleParcours="RAIS"
    Valrech     =BE.RAIS
    TableAffiche(Table_BENEF,taDébut)
fin
si pas Table_BENEF..Vide alors
    MODIFIER..Etat=Actif; MODIFIER..Visible=Vrai
    si Gcas<>2 alors
         SUPPRIME..Etat=Actif; SUPPRIME..Visible=Vrai
    fin
sinon
    MODIFIER..Etat=Grisé; MODIFIER..Visible=Vrai
    si Gcas<>2 alors
         SUPPRIME..Etat=Grisé; SUPPRIME..Visible=Vrai
    fin
fin
```

### SELECTION : clic

Aussi déclenché par le double-clic sur la table en mode sélection (`Table_BENEF..DoubleClic="SELECTION"` dans les déclarations globales).

```windev
Gok=Vrai
Ferme
```

### SUPPRIME : clic

```windev
XTB("HONOR","becleunik",BE.BECLEUNIK,"recherche")
si HTrouve() alors
    Beep
    si OuiNon("Ce bénéficiaire est utilisé. Vous ne pouvez donc pas le supprimer."+RC+"Voulez-vous la liste des dossiers concernés?") alors
         Gbecle=BECLEUNIK
         Ouvre(BENEF2)
         TableAffiche(Table_BENEF,taDébut)
         retour
    sinon
         retour
    fin
fin
// Suppression
si OuiNon("Voulez-vous supprimer l'enregistrement?") alors
    TableSupprime(Table_BENEF)
fin
si pas Table_BENEF..Vide alors
    MODIFIER..Etat=Actif; MODIFIER..Visible=Vrai
    SUPPRIME..Etat=Actif; SUPPRIME..Visible=Vrai
sinon
    MODIFIER..Etat=Grisé; MODIFIER..Visible=Vrai
    SUPPRIME..Etat=Grisé; SUPPRIME..Visible=Vrai
fin
```
