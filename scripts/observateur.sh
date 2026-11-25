#!/bin/sh
# Mesure la consommation du dernier lancement d'un skill : session principale et sous-agents.
# Usage : .claude/scripts/observateur.sh <skill> [session.jsonl] [fin, horodatage ISO UTC]
#   <skill> : le nom tapé après « / » (implement-lot, reverse-windev, frame-lot…).
#   Sans session : la plus récente du projet qui contient /<skill>. Ne compte que ce qui suit son dernier lancement.
# « éq. » = équivalent tokens d'entrée : entrée × 1, cache écrit × 1,25, cache lu × 0,1, sortie × 5.
# Méthode du bilan : .claude/references/observateur.md

SKILL=$1
[ -n "$SKILL" ] || { echo "Usage : $0 <skill> [session.jsonl] [fin ISO UTC]"; exit 2; }
SKILL=${SKILL#/}
MAIN=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
PROJECT=~/.claude/projects/$(echo "$MAIN" | sed 's#[/_]#-#g')
SESSION=${2:-$(for f in $(ls -t "$PROJECT"/*.jsonl); do grep -q "<command-name>/$SKILL<" "$f" && { echo "$f"; break; }; done)}
[ -n "$SESSION" ] || { echo "Aucune session avec /$SKILL dans $PROJECT"; exit 2; }
END=${3:-9999}
AGENTS=${SESSION%.jsonl}/subagents

# Une session en cours peut contenir une ligne incomplète ou vide : on ne garde que le JSON valide.
clean() { jq -cR 'fromjson? // empty' "$1"; }

START=$(clean "$SESSION" | jq -r --arg p "<command-name>/$SKILL<" 'select(.type=="user" and ((.message.content|tostring)|contains($p))) | .timestamp' | tail -1)
[ -n "$START" ] || { echo "Aucun /$SKILL dans $SESSION"; exit 2; }
ARGS=$(clean "$SESSION" | jq -r --arg s "$START" 'select(.type=="user" and .timestamp==$s) | .message.content|tostring' | sed -n 's/.*<command-args>\(.*\)<\/command-args>.*/\1/p' | head -1)
echo "Skill : /$SKILL $ARGS"
echo "Session : $SESSION"
echo "Du $START au $END"

# Une ligne TSV par appel d'outil : agent, durée (s), caractères renvoyés, erreur, catégorie, outil, commande
calls() { # calls <transcript> <nom>
  clean "$1" | jq -rs --arg start "$START" --arg end "$END" --arg who "$2" '
    def secs: sub("\\.[0-9]+Z$";"Z") | fromdate;
    def kind: if .name=="Bash" then
        (.cmd | if test("pdftotext|pdfinfo|xlsx\\.sh") then "extraction"
          elif test("tests\\.sh|vitest|tsc|e2e|eslint|oxlint") then "tests"
          elif test("until |sleep ") then "attente"
          elif test("sed -i|cat >|tee |node - |python") then "écriture"
          elif test("(^|[;&|] *)gh ") then "gh"
          elif test("(^|[;&|] *)git ") then "git"
          elif test("docker (inspect|volume|images|network)|node_modules|\\.env") then "environnement"
          else "lecture" end)
      elif (.name|test("^(Read|Grep|Glob)$")) then "lecture"
      elif (.name|test("^(Edit|Write|NotebookEdit)$")) then "écriture"
      elif (.name|test("^(Monitor|ScheduleWakeup)$")) then "attente"
      elif (.name|test("^(Agent|Task|SendMessage)$")) then "agents"
      elif (.name|test("^(Skill|ToolSearch)$")) then "chargement"
      elif (.name|test("^AskUserQuestion$")) then "utilisateur"
      else "autre" end;
    [ .[] | select(.timestamp >= $start and .timestamp <= $end) ] as $all |
    ([ $all[] | select(.type=="user") | . as $m | (.message.content|arrays)[]? | select(.type=="tool_result")
       | {key:.tool_use_id, value:{ts:$m.timestamp, size:(.content|tostring|length), err:(.is_error // false)}} ] | from_entries) as $res |
    $all[] | select(.type=="assistant") | . as $m | .message.content[]? | select(.type=="tool_use")
    | {id, name, ts:$m.timestamp, cmd:((.input.command // .input.file_path // .input.description // .input.pattern // .input.skill // "") | tostring | gsub("[\n\t]";" "))}
    | . as $u | $res[$u.id] as $r | select($r)
    | [$who, (($r.ts|secs) - ($u.ts|secs)), $r.size, $r.err, ($u|kind), $u.name, ($u.cmd|.[0:140])] | @tsv'
}

# Une ligne TSV par agent : nom, début, durée, requêtes, contexte max, moyen, initial, cache lu, écrit, sortie, éq., effort, modèle
usage() { # usage <transcript> <nom>
  clean "$1" | jq -rs --arg start "$START" --arg end "$END" --arg who "$2" '
    def secs: sub("\\.[0-9]+Z$";"Z") | fromdate;
    [ .[] | select(.timestamp >= $start and .timestamp <= $end and .type=="assistant" and .message.usage and .message.model != "<synthetic>") ] | group_by(.requestId) | map(.[-1]) | sort_by(.timestamp) as $r |
    select($r|length > 0) |
    ($r | map(.message.usage | {i:.input_tokens, w:(.cache_creation_input_tokens//0), c:(.cache_read_input_tokens//0), o:.output_tokens})) as $u |
    [ $who,
      ($r|map(.timestamp)|min|.[11:16]),
      ((($r|map(.timestamp)|max|secs) - ($r|map(.timestamp)|min|secs)) / 60 | floor),
      ($r|length),
      ($u|map(.i+.w+.c)|max),
      ($u|map(.i+.w+.c)|add/length|floor),
      ($u[0]|.i+.w+.c),
      ($u|map(.c)|add), ($u|map(.w)|add), ($u|map(.o)|add),
      ($u|map(.i + 1.25*.w + 0.1*.c + 5*.o)|add|floor),
      ($r|map(.effort // "?")|unique|join(",")),
      ($r|map(.message.model // "?" | sub("^claude-";""))|unique|join(",")) ] | @tsv'
}

TMP=$(mktemp -d)
usage "$SESSION" "session principale" > "$TMP/usage.tsv"
calls "$SESSION" "session principale" > "$TMP/calls.tsv"
for meta in "$AGENTS"/*.meta.json; do
  [ -f "$meta" ] || continue
  NAME=$(jq -r '"\(.description) [\(.agentType)]"' "$meta")
  usage "${meta%.meta.json}.jsonl" "$NAME" >> "$TMP/usage.tsv"
  calls "${meta%.meta.json}.jsonl" "$NAME" >> "$TMP/calls.tsv"
done

echo
echo "## Par agent"
echo "| Agent | Modèle | Effort | Début (UTC) | Durée (min) | Requêtes | Contexte initial | Contexte max | Contexte moyen | Cache lu | Cache écrit | Sortie | Éq. | Part |"
echo "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"
sort -t'	' -k2 "$TMP/usage.tsv" | awk -F'\t' '{l[NR]=$0; t+=$11} END{for(i=1;i<=NR;i++){split(l[i],f,"\t"); printf "| %s | %s | %s | %s | %s | %s | %dk | %dk | %dk | %.2fM | %dk | %.1fk | %dk | %d %% |\n", f[1],f[13],f[12],f[2],f[3],f[4],f[7]/1000,f[5]/1000,f[6]/1000,f[8]/1e6,f[9]/1000,f[10]/1000,f[11]/1000,100*f[11]/t} printf "| **Total** | | | | | | | | | | | | **%dk** | |\n", t/1000}'

echo
echo "## Appels d'outils par agent et catégorie"
echo "| Agent | Catégorie | Appels | Temps (s) | Caractères renvoyés | Erreurs |"
echo "|---|---|---|---|---|---|"
awk -F'\t' '{k=$1"\t"$5; n[k]++; d[k]+=$2; s[k]+=$3; if($4=="true") e[k]++} END{for(k in n){split(k,f,"\t"); printf "| %s | %s | %d | %d | %d | %d |\n", f[1],f[2],n[k],d[k],s[k],e[k]}}' "$TMP/calls.tsv" | sort

echo
echo "## Fichiers lus plusieurs fois"
awk -F'\t' '$6=="Read"{n[$1"\t"$7]++} END{for(k in n) if(n[k]>1){split(k,f,"\t"); printf "- %d× · %s : `%s`\n", n[k], f[1], f[2]}}' "$TMP/calls.tsv" | sort -rn | head -10

echo
echo "## Appels les plus longs"
sort -t'	' -k2 -rn "$TMP/calls.tsv" | head -10 | awk -F'\t' '{printf "- %ds · %s · %s : `%s`\n", $2, $1, $5, $7}'

echo
echo "## Sorties les plus volumineuses"
sort -t'	' -k3 -rn "$TMP/calls.tsv" | head -10 | awk -F'\t' '{printf "- %d car. · %s · %s : `%s`\n", $3, $1, $5, $7}'

echo
echo "## Appels en erreur"
awk -F'\t' '$4=="true"{printf "- %s · %s : `%s`\n", $1, $6, substr($7,1,100)}' "$TMP/calls.tsv" | head -15

rm -rf "$TMP"
