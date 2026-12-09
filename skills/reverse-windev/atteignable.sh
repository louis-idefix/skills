#!/bin/bash
# Repère le code mort : ce qu'on atteint en partant des points d'entrée de l'application.
# Usage : .claude/skills/reverse-windev/atteignable.sh [<catégorie>/<NOM> …]
#   Points d'entrée par défaut : la ligne « Point d'entrée : » de docs/reverse/resultat/etat.md
#   (objets séparés par des virgules), plus procedures/code_projet s'il existe.
#
# Un objet A mène à un objet B quand le code de A (lignes commentées exclues) :
#   fenêtre B : Ouvre / OuvreFille / OuvreSoeur / OuvrePopup / Utilise (B)
#   état B    : iImprimeEtat / iAperçu… (B)
#   procédures B : appelle l'une des procédures déclarées dans B (ou par `ÉvalueExpression("<préfixe>"+…)`, lien indirect)
#   classe B  : l'instancie (`est un B`, `allouer un B`) ou appelle `B::`
#   table B   : la nomme (code ou liaison fichier) — volontairement large : une table n'est jamais
#               déclarée morte sur une simple absence d'alias
# Un nom construit (`Ouvre("SAISIE_"+gnAnnee)`) mène à tous les objets qui commencent par le préfixe :
# ce lien est « indirect », à vérifier.
#
# Sortie : les objets atteints indirectement seulement (avec leur appel), puis les objets non atteints
# (candidats code mort), chacun avec ses appelants, eux-mêmes non atteints.

ROOT=$(git rev-parse --show-toplevel)/docs/reverse
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

ENTREES=("$@")
if [ ${#ENTREES[@]} -eq 0 ]; then
  LIGNE=$(grep -m1 "^Point d'entrée : " "$ROOT/resultat/etat.md" 2>/dev/null | sed "s/^Point d'entrée : //")
  IFS=', ' read -ra ENTREES <<< "$LIGNE"
  if [ ${#ENTREES[@]} -eq 0 ] || [[ "$LIGNE" == "à déterminer"* ]]; then
    echo "Point d'entrée inconnu : fixe la ligne « Point d'entrée : » d'etat.md, ou passe les objets en argument." >&2
    exit 1
  fi
  [ -d "$ROOT/procedures/code_projet" ] && [[ " ${ENTREES[*]} " != *" procedures/code_projet "* ]] && ENTREES+=(procedures/code_projet)
fi

# Corpus : un fichier par objet, sources sans commentaires (// hors URL)
OBJETS=()
for d in "$ROOT"/*/*/; do
  o=${d#$ROOT/}; o=${o%/}
  case "$o" in resultat/*) continue ;; esac
  grep -q "^- ➖ ${o#*/}\b" "$ROOT/resultat/etat.md" 2>/dev/null && continue
  OBJETS+=("$o")
  cat "$d"sources/code-brut.md "$d"sources/export-windev.txt 2>/dev/null \
    | sed -E 's#(^|[^:"])//.*#\1#' > "$TMP/${o/\//__}"
done

motif() {
  local cat=${1%%/*} nom=${1#*/} src="$ROOT/$1/sources/code-brut.md"
  case "$cat" in
    fenetres) echo "\\b(Ouvre(Fille|Soeur|Sœur|Popup)?|Utilise)\\s*\\(\\s*\"?$nom\\b" ;;
    etats)    echo "\\biImprime(Etat|État)\\w*\\s*\\(\\s*\"?$nom\\b|\\biAper\\w*\\s*\\(\\s*\"?$nom\\b" ;;
    procedures)
      local p; p=$(grep -ohiE '^\s*proc[eé]dure\s+[A-Za-z_][A-Za-z0-9_]*' "$src" 2>/dev/null \
        | sed -E 's/^\s*[^ ]+\s+//' | grep -v '::' | sort -u | paste -sd'|')
      [ -n "$p" ] && echo "\\b($p)\\s*\\(" ;;
    classes)
      local d; d=$(grep -oiE '^\s*[A-Za-z_][A-Za-z0-9_]*\s+est une classe' "$src" 2>/dev/null | awk '{print $1}' | head -1)
      nom=${d:-$nom}
      echo "\\b(est une?|est un objet|allouer une?)\\s+$nom\\b|\\b$nom::" ;;
    schemas)  echo "\\b$nom\\b" ;;
  esac
}

# Liens directs : « appelant appelé direct »
for t in "${OBJETS[@]}"; do
  m=$(motif "$t"); [ -n "$m" ] || continue
  ( cd "$TMP" && grep -liE "$m" -- * 2>/dev/null ) | while read -r f; do
    s=${f/__//}; [ "$s" = "$t" ] || echo "$s $t direct"
  done
done > "$TMP/.liens"

# Liens indirects : nom construit par un préfixe constant
( cd "$TMP" && grep -oiE '\b(Ouvre\w*|iImprime(Etat|État)\w*)\s*\(\s*"[A-Za-z0-9_]+"\s*\+' -- * 2>/dev/null ) \
  | sed -E 's/^([^:]+):.*"([A-Za-z0-9_]+)".*/\1 \2/' | sort -u | while read -r f pre; do
    s=${f/__//}
    for t in "${OBJETS[@]}"; do
      n=${t#*/}
      [[ "${n,,}" == "${pre,,}"* && "$s" != "$t" ]] && echo "$s $t indirect:$pre"
    done
  done >> "$TMP/.liens"

# Procédure appelée par un nom construit (`ÉvalueExpression("CALCUL_"+nAnnee+…)`) :
# mène à la collection qui déclare une procédure commençant par le préfixe
( cd "$TMP" && grep -oiE '\b(ÉvalueExpression|EvalueExpression|ExécuteTraitement|Exécute)\s*\(\s*"[A-Za-z0-9_]+"\s*\+' -- * 2>/dev/null ) \
  | sed -E 's/^([^:]+):.*"([A-Za-z0-9_]+)".*/\1 \2/' | sort -u | while read -r f pre; do
    s=${f/__//}
    for t in "${OBJETS[@]}"; do
      [ "${t%%/*}" = procedures ] && [ "$s" != "$t" ] || continue
      grep -qiE "^\s*proc[eé]dure\s+${pre}" "$ROOT/$t/sources/code-brut.md" 2>/dev/null && echo "$s $t indirect:$pre"
    done
  done >> "$TMP/.liens"

printf '%s\n' "${ENTREES[@]}" > "$TMP/.entrees"
printf '%s\n' "${OBJETS[@]}" > "$TMP/.objets"

# Parcours depuis les entrées : liens directs seuls, puis avec les liens indirects.
# Chaque ligne de sortie est préfixée de sa section, pour trier dans chaque section.
awk -v E="$TMP/.entrees" -v O="$TMP/.objets" '
  BEGIN { while ((getline l < E) > 0) ent[l]=1; while ((getline l < O) > 0) obj[l]=1 }
  { src[NR]=$1; dst[NR]=$2; kind[NR]=$3; n=NR }
  function parcours(avecIndirect, vu,   k, i, chg) {
    for (k in ent) vu[k]=1
    do { chg=0
      for (i=1; i<=n; i++) if ((src[i] in vu) && !(dst[i] in vu) && (avecIndirect || kind[i]=="direct")) { vu[dst[i]]=1; chg=1 }
    } while (chg)
  }
  END {
    parcours(0, direct); parcours(1, tous)
    for (k in ent) if (!(k in obj)) print "0|Point d entrée introuvable : " k
    nd=0; for (k in direct) if (k in obj) nd++
    print "1|Atteints directement depuis " length(ent) " point(s) d entrée : " nd " objets sur " length(obj)
    print "2|"; print "2|## Atteints seulement par un nom construit (à vérifier)"
    c=0
    for (k in obj) if ((k in tous) && !(k in direct)) {
      via=""; for (i=1;i<=n;i++) if (dst[i]==k && (src[i] in tous)) via=via (via?", ":"") src[i] (kind[i]=="direct" ? " (lui-même atteint par un nom construit)" : " (préfixe " substr(kind[i],10) ")")
      print "3|- " k " — via " via; c++ }
    if (!c) print "3|(aucun)"
    print "4|"; print "4|## Non atteints (candidats code mort)"
    c=0
    for (k in obj) if (!(k in tous)) {
      ap=""; for (i=1;i<=n;i++) if (dst[i]==k) ap=ap (ap?", ":"") src[i]
      print "5|- " k " — " (ap ? "appelé seulement par " ap ", non atteint(s)" : "aucun appelant"); c++ }
    if (!c) print "5|(aucun)"
  }' "$TMP/.liens" | sort -s -t'|' -k1,1n | cut -d'|' -f2-
