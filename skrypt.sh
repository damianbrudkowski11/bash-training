#!/usr/bin/env bash
set -euo pipefail

PLIKI="pliki.txt"
if [[ ! -f "$PLIKI" ]]; then
    echo "Brak pliku $PLIKI" >&2
    exit 2
fi
KATALOG="moje pliki"
mkdir -p "$KATALOG"
echo "test" > "$KATALOG/notatka.txt"
SRODOWISKO="sit"
echo "Deploy na: $SRODOWISKO"
STRONY=$(grep "\.page$" pliki.txt || true) 
echo "Koniec, strony: $STRONY"
