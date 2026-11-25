#!/bin/sh
# Lance les vérifications du checkout courant (dépôt principal ou worktree d'agent) dans les images Docker du projet.
# Usage : .claude/scripts/tests.sh [all|front|back|e2e] [fichiers ou filtres vitest…]
#   front : tsc + vitest du front · back : tsc + tests unitaires · e2e : e2e sur une base jetable · all (défaut) : les trois
# Sortie : une ligne par étape, les tests en échec, le chemin du journal complet. Code de sortie 0 si tout est vert.

WT=$(git rev-parse --show-toplevel) || exit 2
MAIN=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
P=$(sed -n 's/^PROJECT_NAME=//p' "$MAIN/.env" | tr -d "\"'")
[ -n "$P" ] || { echo "PROJECT_NAME introuvable dans $MAIN/.env"; exit 2; }
BACK=ac_${P}_backend
FRONT=ac_${P}_frontend
docker inspect "$BACK" "$FRONT" >/dev/null 2>&1 || { echo "Conteneurs $BACK / $FRONT absents : lancer docker compose up -d dans $MAIN"; exit 2; }

MODE=${1:-all}
[ $# -gt 0 ] && shift
LOGS=$(mktemp -d "${TMPDIR:-/tmp}/tests-$P-XXXX")
FAILED=0
QUIET="-e NO_COLOR=1 -e NPM_CONFIG_UPDATE_NOTIFIER=false"

BACK_IMAGE=$(docker inspect -f '{{.Config.Image}}' "$BACK")
FRONT_IMAGE=$(docker inspect -f '{{.Config.Image}}' "$FRONT")
BACK_MODULES=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/usr/src/app/node_modules"}}{{.Name}}{{end}}{{end}}' "$BACK")
NETWORKS=$(docker inspect -f '{{range $name, $_ := .NetworkSettings.Networks}}{{$name}} {{end}}' "$BACK")

report() { # report <étape> <journal> <code>
  if [ "$3" -eq 0 ]; then
    echo "✅ $1 $(grep -E '^ +Tests +[0-9]' "$2" | tail -1 | sed -E 's/ +/ /g')"
  else
    FAILED=1
    echo "❌ $1 $(grep -E '^ +Tests +[0-9]' "$2" | tail -1 | sed -E 's/ +/ /g')"
    grep -E 'error TS|^ *(FAIL|×) |AssertionError|^ *Error: ' "$2" | sed -E 's/^ +//' | sort -u | head -20
  fi
}

in_front() {
  docker run --rm $QUIET --entrypoint "" -v "$WT/src/frontend:/home/node/app" \
    -v "$MAIN/src/frontend/node_modules:/home/node/app/node_modules" \
    -w /home/node/app "$FRONT_IMAGE" sh -c "$1"
}

in_back() {
  docker run --rm $QUIET --entrypoint "" -v "$WT/src/backend:/usr/src/app" \
    -v "$BACK_MODULES:/usr/src/app/node_modules" -w /usr/src/app "$BACK_IMAGE" sh -c "$1"
}

run_front() {
  # .next périmé = fausses erreurs tsc ; jamais supprimé dans le dépôt principal, où tourne le next dev
  CLEAN=""
  [ "$WT" != "$MAIN" ] && CLEAN="rm -rf .next && "
  in_front "${CLEAN}npx next typegen >/dev/null 2>&1 && npx tsc --noEmit" > "$LOGS/front-tsc.log" 2>&1
  report "front tsc" "$LOGS/front-tsc.log" $?
  in_front "npx vitest run $*" > "$LOGS/front-tests.log" 2>&1
  report "front tests" "$LOGS/front-tests.log" $?
}

run_back() {
  in_back "npx tsc --noEmit" > "$LOGS/back-tsc.log" 2>&1
  report "back tsc" "$LOGS/back-tsc.log" $?
  in_back "npx vitest run $*" > "$LOGS/back-tests.log" 2>&1
  report "back tests" "$LOGS/back-tests.log" $?
}

run_e2e() {
  DB="ac-$P-test-$(basename "$LOGS" | tr 'A-Z' 'a-z')"
  NAME="tests-$P-$(basename "$LOGS")"
  ENV_FILE="$LOGS/e2e.env"
  # .env du backend sans guillemets (refusés par --env-file), pointé sur une base jetable
  grep -E '^[A-Z0-9_]+=' "$MAIN/src/backend/.env" | sed -E "s/^([A-Z0-9_]+)=['\"](.*)['\"]$/\1=\2/" \
    | grep -vE '^(DB_HOST|DB_PORT|DB_NAME)=' > "$ENV_FILE"
  printf 'DB_HOST=ac_%s_database\nDB_PORT=5432\nDB_NAME=%s\n' "$P" "$DB" >> "$ENV_FILE"
  docker exec "ac_${P}_database" createdb -U postgres "$DB" || { echo "❌ e2e : base $DB non créée"; FAILED=1; return; }
  docker create --name "$NAME" $QUIET --entrypoint "" --env-file "$ENV_FILE" -v "$WT/src/backend:/usr/src/app" \
    -v "$BACK_MODULES:/usr/src/app/node_modules" -w /usr/src/app "$BACK_IMAGE" \
    sh -c "npx vitest run --config ./vitest.config.e2e.ts $*" >/dev/null
  for network in $NETWORKS; do docker network connect "$network" "$NAME"; done
  docker start -a "$NAME" > "$LOGS/e2e.log" 2>&1
  CODE=$?
  docker rm "$NAME" >/dev/null
  docker exec "ac_${P}_database" dropdb -U postgres "$DB" >/dev/null
  rm -f "$ENV_FILE"
  report "e2e" "$LOGS/e2e.log" $CODE
}

case "$MODE" in
  front) run_front "$@" ;;
  back) run_back "$@" ;;
  e2e) run_e2e "$@" ;;
  all) run_front; run_back; run_e2e ;;
  *) echo "Usage : $0 [all|front|back|e2e] [fichiers…]"; exit 2 ;;
esac

echo "Journal : $LOGS"
exit $FAILED
