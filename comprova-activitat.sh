#!/usr/bin/env bash
# Ús: ./executa.sh activitat.json [sortida.md]
set -u

JSON="${1:?Falta el fitxer JSON}"
OUT="${2:-resultat.md}"

VERD=$'\e[1;42;30m'
VERMELL=$'\e[1;41;97m'
RESET=$'\e[0m'

command -v jq >/dev/null || { echo "Cal instal·lar jq"; exit 1; }

jq empty "$JSON" || { echo "JSON invàlid"; exit 1; }

jq -e '.activitat.preguntes | type == "array"' "$JSON" >/dev/null \
  || { echo "Falta l'array 'activitat.preguntes'"; exit 1; }

N=$(jq '.activitat.preguntes | length' "$JSON")
[ "$N" -gt 0 ] || { echo "No hi ha preguntes"; exit 1; }

{
  echo "# $(jq -r '.activitat.titol' "$JSON")"
  echo
  echo "Data: $(jq -r '.activitat.data' "$JSON")  "
  echo "Mòdul: $(jq -r '.activitat.modul' "$JSON")  "
  echo "Resultat Aprenentatge: $(jq -r '.activitat.resultat_aprenentatge' "$JSON")  "
  
  echo "Autor: $(jq -r '.activitat.autor' "$JSON")"
  echo
} > "$OUT"

for ((i=0; i<N; i++)); do
  NUM=$(jq -r ".activitat.preguntes[$i].numero" "$JSON")
  TIT=$(jq -r ".activitat.preguntes[$i].titol" "$JSON")
  CODE=$(jq -r ".activitat.preguntes[$i].code" "$JSON")

  RES=$(bash -c "$CODE" 2>&1)
  RC=$?

  if [ "$RC" -eq 0 ]; then
    ESTAT="${VERD} OK ${RESET}"
  else
    ESTAT="${VERMELL} KO ${RESET}"
  fi

  printf "%-4s %-50.50s %s\n" "$NUM." "$TIT" "$ESTAT"

  {
    echo "## $NUM. $TIT"
    echo
    echo '```'
    echo "$RES"
    echo '```'
    echo
    echo "Resultat: $([ "$RC" -eq 0 ] && echo OK || echo KO) (codi de sortida: $RC)"
    echo
  } >> "$OUT"
done

echo "Document generat: $OUT"
