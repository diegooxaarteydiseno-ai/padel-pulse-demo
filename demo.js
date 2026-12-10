/* Padel Pulse Demo: la prueba dura 5 días desde el primer uso (app y web).
   Es un límite sencillo: se guarda la fecha del primer uso en este móvil o navegador.
   Se carga lo primero en cada pantalla; si la prueba terminó, detiene la carga y salta al aviso (demo-fin.html),
   así la app ni siquiera llega a arrancar. */
(function () {
  'use strict';

  var DIAS = 5;
  var K_INICIO = 'padelPulseDemoInicio';
  var K_ULTIMO = 'padelPulseDemoUltimo';
  var DIA_MS = 24 * 60 * 60 * 1000;

  function leer(k) { try { return window.localStorage.getItem(k); } catch (e) { return null; } }
  function guardar(k, v) { try { window.localStorage.setItem(k, String(v)); } catch (e) {} }

  // La hora nunca retrocede: si alguien atrasa el reloj del móvil, se sigue contando desde la última hora vista.
  function ahora() {
    var t = Date.now();
    var u = parseInt(leer(K_ULTIMO), 10);
    if (u && u > t) t = u;
    guardar(K_ULTIMO, t);
    return t;
  }

  var inicio = parseInt(leer(K_INICIO), 10);
  var t0 = ahora();
  if (!inicio || inicio > t0) { inicio = t0; guardar(K_INICIO, inicio); }

  function caducada() { return ahora() - inicio >= DIAS * DIA_MS; }

  if (caducada()) {
    try { window.stop(); } catch (e) {}      // primero se detiene esta página (no se ejecuta nada más de ella)
    location.replace('demo-fin.html');       // y después se abre el aviso
    return;
  }

  // Si la prueba termina mientras la app está abierta, se recarga y sale el aviso.
  setInterval(function () { if (caducada()) location.reload(); }, 60000);
  document.addEventListener('visibilitychange', function () { if (!document.hidden && caducada()) location.reload(); });
})();
