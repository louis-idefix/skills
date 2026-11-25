#!/bin/sh
# Affiche un classeur xlsx en texte, une section par feuille, une ligne par rangée, cellules séparées par « ; ».
# Usage : .claude/scripts/xlsx.sh <fichier.xlsx> [nombre max de rangées par feuille, 50 par défaut]
# Passe par une image node jetable : ni Python ni unzip sur la machine, et aucune dépendance de l'application.
# exceljs est installé une seule fois dans le volume Docker « claude-xlsx », réutilisé ensuite.

# Sans ce contrôle, Docker crée un dossier (propriétaire root) à la place d'un fichier absent
[ -f "$1" ] || { echo "Classeur introuvable : $1"; exit 2; }
FILE=$(realpath "$1") || exit 2
MAX=${2:-50}
IMAGE=node:24-alpine
VOLUME=claude-xlsx

docker run --rm -e NPM_CONFIG_UPDATE_NOTIFIER=false -v "$VOLUME:/opt/xlsx" "$IMAGE" \
  sh -c '[ -d /opt/xlsx/node_modules/exceljs ] || npm install --silent --prefix /opt/xlsx exceljs@4.4.0 >/dev/null 2>&1' \
  || { echo "Installation d'exceljs impossible dans le volume $VOLUME"; exit 2; }

docker run --rm -e NODE_PATH=/opt/xlsx/node_modules -v "$VOLUME:/opt/xlsx:ro" \
  -v "$FILE:/tmp/classeur.xlsx:ro" "$IMAGE" node -e '
const ExcelJS = require("exceljs");
const max = Number(process.argv[1]);
new ExcelJS.Workbook().xlsx.readFile("/tmp/classeur.xlsx").then((book) => {
  book.eachSheet((sheet) => {
    console.log(`## ${sheet.name} (${sheet.rowCount} rangées)`);
    sheet.eachRow((row, n) => {
      if (n <= max) console.log(row.values.slice(1).map((v) => (v && typeof v === "object" ? (v.text ?? v.result ?? (v instanceof Date ? v.toISOString().slice(0, 10) : JSON.stringify(v))) : v ?? "")).join(";"));
    });
  });
});' "$MAX"
