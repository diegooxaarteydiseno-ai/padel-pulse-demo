#!/usr/bin/env bash
# Prepara la carpeta "sitio" de la demo a partir de la versión final (repositorio marcador).
# La versión final NO se modifica: aquí solo se descargan sus archivos y se les aplican los cambios de la demo.
#   1) la demo guarda sus partidos en /demo de Firebase (no se mezcla con los de la versión final)
#   2) se carga demo.js (límite de 5 días) al principio de las 4 pantallas
#   3) el título pasa a "Padel Pulse Demo"
# Si la versión final cambia y algún cambio ya no encaja, el script se detiene con un error claro.
set -euo pipefail

ORIGEN="${ORIGEN:-https://raw.githubusercontent.com/diegooxaarteydiseno-ai/marcador/main}"
DESTINO="${DESTINO:-sitio}"

rm -rf "$DESTINO" build
mkdir -p "$DESTINO" build

for f in inicio.html index.html mandoA.html mandoB.html intro.js logo.jpg intro.mp4; do
  if [[ "$ORIGEN" == http* ]]; then
    curl -fsSL --retry 3 "$ORIGEN/$f" -o "$DESTINO/$f"
  else
    cp "$ORIGEN/$f" "$DESTINO/$f"
  fi
  [ -s "$DESTINO/$f" ] || { echo "ERROR: $f está vacío"; exit 1; }
done
cp demo.js demo-fin.html "$DESTINO/"

python3 -I - "$DESTINO" <<'PY'
import sys, re, pathlib
d = pathlib.Path(sys.argv[1])

def leer(nombre):
    return (d / nombre).read_text(encoding='utf-8')

def cambiar(nombre, viejo, nuevo, minimo=1):
    t = leer(nombre)
    n = t.count(viejo)
    if n < minimo:
        sys.exit(f'ERROR: en {nombre} no aparece «{viejo}» (esperado {minimo}, hay {n}). '
                 'La versión final cambió: hay que revisar preparar.sh')
    (d / nombre).write_text(t.replace(viejo, nuevo), encoding='utf-8')

# 1) Partidos y logo de la demo en su propia zona de Firebase
for f in ['index.html', 'mandoA.html', 'mandoB.html']:
    cambiar(f, "DB_URL + '/logo.json'", "DB_URL + '/demo/logo.json'")
    cambiar(f, "DB_URL + '/pistas/'", "DB_URL + '/demo/pistas/'", 2)
    t = leer(f)
    if t.count('firebasedatabase.app') != 1 or re.search(r"DB_URL \+ '/(pistas|logo)", t):
        sys.exit(f'ERROR: {f} todavía apunta a rutas de la versión final de Firebase')

# 2) Límite de 5 días en las 4 pantallas
for f in ['inicio.html', 'index.html', 'mandoA.html', 'mandoB.html']:
    cambiar(f, '<meta charset="UTF-8">', '<meta charset="UTF-8">\n<script src="demo.js"></script>')
    if leer(f).count('demo.js') != 1:
        sys.exit(f'ERROR: {f} no quedó con demo.js exactamente una vez')

# 3) Título
for f in ['inicio.html', 'index.html']:
    cambiar(f, '<title>Padel Pulse</title>', '<title>Padel Pulse Demo</title>')

# Palabras de cada pareja, para que el PDF diga lo mismo que hace la app
t = leer('mandoA.html')
m = re.search(r"pareja === 'A' \? '([^']+)' : '([^']+)'", t)
a, b = (m.group(1), m.group(2)) if m else ('punto', 'tanto')
pathlib.Path('build/palabras.env').write_text(f'PALABRA_A={a}\nPALABRA_B={b}\n', encoding='utf-8')
print(f'Demo preparada. Palabras de voz: pareja A «{a}», pareja B «{b}»')
PY

ls -l "$DESTINO"
.
