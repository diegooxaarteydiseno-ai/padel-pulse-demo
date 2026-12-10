# Padel Pulse Demo

Versión de demostración de Padel Pulse. **No contiene copia del código de la versión final**: cada vez que se ejecuta, descarga los archivos del repositorio `marcador`, les aplica los cambios de la demo y compila.

Cambios de la demo (ver `preparar.sh`):

- Límite de **5 días** desde el primer uso, en la APK y en la web (`demo.js`). Al terminar sale un aviso (`demo-fin.html`) con el WhatsApp.
- Los partidos de la demo se guardan en `/demo` de Firebase, separados de los de la versión final.
- Nombre «Padel Pulse Demo» e identificador de app distinto, para poder tener las dos instaladas.

Resultado de cada ejecución  (pestaña **Actions → Compilar Demo**):

- **Releases**: `Padel-Pulse-Demo.zip` (APK + PDF de instrucciones) y el PDF suelto.
- **Web**: el marcador, publicado con GitHub Pages (Settings → Pages → Source: GitHub Actions).

Para actualizar la demo con lo último de la versión final: Actions → Compilar Demo → Run workflow.
