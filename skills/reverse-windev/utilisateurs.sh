#!/bin/sh
# Liste les objets du reverse qui se servent d'une table, d'une collection de procédures ou d'une classe.
# Usage : .claude/skills/reverse-windev/utilisateurs.sh <catégorie>/<NOM> [ALIAS]
#   schemas/<TABLE> [ALIAS] : usages `TABLE.` / `ALIAS.`, nom passé à une fonction, liaisons fichier des exports
#   procedures/<NOM>        : appels de l'une des procédures déclarées dans sa source
#   classes/<NOM>           : instanciation `est un <NOM>`, méthodes `<NOM>::`
# Cherche dans sources/code-brut.md et sources/export-windev.txt de tous les objets, sauf l'objet lui-même.
# Sortie : une ligne par utilisateur, « <catégorie>/<NOM> : <sources où l'usage apparaît> », ou « (aucun) ».

OBJ=${1%/}
[ -n "$OBJ" ] || { echo "Usage : $0 <catégorie>/<NOM> [ALIAS]"; exit 2; }
ROOT=$(git rev-parse --show-toplevel)/docs/reverse
[ -d "$ROOT/$OBJ" ] || { echo "Objet introuvable : $ROOT/$OBJ"; exit 2; }
CAT=${OBJ%%/*}
NOM=${OBJ#*/}
ALIAS=$2

case "$CAT" in
  schemas)
    NOMS=$NOM; [ -n "$ALIAS" ] && NOMS="$NOM|$ALIAS"
    MOTIF="\\b($NOMS)\\.[A-Za-z_]|\\(\\s*\"?$NOM\\b" ;;
  procedures)
    PROCS=$(grep -ohiE '^\s*proc[eé]dure\s+[A-Za-z_][A-Za-z0-9_]*' "$ROOT/$OBJ/sources/code-brut.md" 2>/dev/null \
      | sed -E 's/^\s*[^ ]+\s+//' | grep -v '::' | sort -u | paste -sd'|')
    [ -n "$PROCS" ] || { echo "(aucune procédure déclarée dans $OBJ/sources/code-brut.md)"; exit 0; }
    MOTIF="\\b($PROCS)\\s*\\(" ;;
  classes)
    # Le nom déclaré (« cDasEDI est une Classe ») peut différer du nom du dossier (cDASEDI)
    DECL=$(grep -oiE '^\s*[A-Za-z_][A-Za-z0-9_]*\s+est une classe' "$ROOT/$OBJ/sources/code-brut.md" 2>/dev/null | awk '{print $1}' | head -1)
    NOM=${DECL:-$NOM}
    MOTIF="\\b(est une?|est un objet|allouer une?)\\s+$NOM\\b|\\b$NOM::" ;;
  *) echo "Catégorie sans utilisateurs à chercher : $CAT"; exit 2 ;;
esac

# WLangage ne distingue pas les majuscules : recherche insensible à la casse
grep -liE "$MOTIF" "$ROOT"/*/*/sources/code-brut.md "$ROOT"/*/*/sources/export-windev.txt 2>/dev/null \
  | sed "s#^$ROOT/##" | grep -v "^$CAT/${1#*/}/" \
  | awk -F/ '{o=$1"/"$2; s[o]=s[o] (s[o]?", ":"") $4} END{for(o in s) print o" : "s[o]}' | sort \
  | grep . || echo "(aucun)"
