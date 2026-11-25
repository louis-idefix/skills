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


