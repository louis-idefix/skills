#!/bin/sh
# Hook PreToolUse sur Read : refuse la lecture d'un PDF entier, ou de plus de 2 pages.
# Un export WinDev fait 200k caractères et plus ; lu en entier ou par grandes plages, il reste
# dans le contexte de l'agent et se repaie à chaque requête suivante.
IN=$(cat)
FICHIER=$(printf '%s' "$IN" | jq -r '.tool_input.file_path // empty')
PAGES=$(printf '%s' "$IN" | jq -r '.tool_input.pages // empty')
case "$FICHIER" in
  *.pdf|*.PDF) ;;
  *) exit 0 ;;
esac

# Nombre de pages demandées : "3" → 1, "1-5" → 5, "2,7" → 2
NB=0
if [ -n "$PAGES" ]; then
  NB=$(printf '%s' "$PAGES" | tr ',' '\n' | awk -F- '
    /^ *[0-9]+ *$/ {n+=1; next}
    /^ *[0-9]+ *- *[0-9]+ *$/ {n+=$2-$1+1; next}
    {n+=99}
    END {print n+0}')
fi
[ -n "$PAGES" ] && [ "$NB" -le 2 ] && exit 0

TXT="${FICHIER%.*}.txt"
if [ -z "$PAGES" ]; then
  echo "Lecture d'un PDF entier refusée : elle reste dans ton contexte et se repaie à chaque requête." >&2
else
  echo "Lecture de $NB pages de PDF refusée (2 au plus) : elles restent dans ton contexte et se repaient à chaque requête." >&2
fi
if [ -f "$TXT" ]; then
  echo "Lis son texte extrait, $TXT, par zones : grep -n '<motif>' pour situer, puis sed -n '<début>,<fin>p'." >&2
else
  echo "Extrais son texte (pdftotext -layout \"$FICHIER\" \"$TXT\"), puis lis-le par zones : grep -n, puis sed -n." >&2
fi
echo "Read sur un PDF reste possible avec pages, pour une ou deux pages illisibles en texte (capture d'écran, tableau)." >&2
exit 2
