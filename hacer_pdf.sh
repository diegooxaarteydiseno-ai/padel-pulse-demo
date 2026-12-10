#!/usr/bin/env bash
# Crea "build/Instrucciones Padel Pulse Demo.pdf" con Chrome sin pantalla.
# Necesita haber ejecutado antes preparar.sh (usa sitio/logo.jpg y build/palabras.env).
set -euo pipefail

PALABRA_A=punto
PALABRA_B=tanto
[ -f build/palabras.env ] && . build/palabras.env

REPO="${GITHUB_REPOSITORY:-diegooxaarteydiseno-ai/padel-pulse-demo}"
DUENO="${REPO%%/*}"
NOMBRE="${REPO##*/}"
WEB="https://$(echo "$DUENO" | tr 'A-Z' 'a-z').github.io/${NOMBRE}/"

NAV="${CHROME:-$(command -v google-chrome || command -v chromium || command -v chromium-browser || true)}"
[ -n "$NAV" ] || { echo "ERROR: no encuentro Chrome para crear el PDF"; exit 1; }

mkdir -p build/pdf
ffmpeg -y -loglevel error -i sitio/logo.jpg -vf scale=480:-1 -q:v 3 build/pdf/logo.jpg
sed -e "s#{{PALABRA_A}}#${PALABRA_A}#g" \
    -e "s#{{PALABRA_B}}#${PALABRA_B}#g" \
    -e "s#{{WEB}}#${WEB}#g" \
    instrucciones.html > build/pdf/instrucciones.html

SALIDA="build/Instrucciones Padel Pulse Demo.pdf"
"$NAV" --headless=new --no-sandbox --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="$SALIDA" "file://$PWD/build/pdf/instrucciones.html" 2>/dev/null
[ -s "$SALIDA" ] || { echo "ERROR: no se creó el PDF"; exit 1; }
echo "PDF creado: $SALIDA (dirección web: $WEB)"
