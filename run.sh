#!/usr/bin/env bash
# run.sh - paleidzia src/multi.asm MARS emuliatoriuje ir issaugo rezultata.
# Naudojimas: ./run.sh
# Reikia: Java (Ubuntu/Debian/Mint: sudo apt install default-jre)

set -e                                   # sustoti esant klaidai

cd "$(dirname "$0")"                     # dirbam repozitorijos aplanke

MARS="tools/Mars45.jar"                  # MARS emuliatorius
SRC="src/multi.asm"                      # programa
OUT="results/output.txt"                 # rezultato failas

if ! command -v java >/dev/null 2>&1; then
    echo "Klaida: nerasta Java. Idiekite: sudo apt install default-jre" >&2
    exit 1
fi

mkdir -p results                         # sukuriam results aplanka, jei jo nera

# nc = be MARS autoriniu teisiu pranesimo, isvestis -> failas
java -jar "$MARS" nc "$SRC" > "$OUT"

cat "$OUT"                               # parodom rezultata ekrane
echo "Rezultatas issaugotas: $OUT"
