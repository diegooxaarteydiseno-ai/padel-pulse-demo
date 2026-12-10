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
/* Aviso de días restantes con el estilo de la app */ document.addEventListener('DOMContentLoaded', function () { function avisoDias() { var restante = inicio + DIAS * DIA_MS - ahora(); var b = document.getElementById('pp-demo-aviso'); if (!b) { b = document.createElement('div'); b.id = 'pp-demo-aviso'; b.style.cssText = "position:fixed;left:50%;bottom:14px;transform:translateX(-50%);z-index:90;pointer-events:none;padding:8px 20px;border-radius:999px;border:2px solid #8dff00;background:rgba(0,0,0,.6);color:#8dff00;font:700 16px/1.1 'Barlow Condensed','Roboto Condensed','Arial Narrow',Arial,sans-serif;letter-spacing:.12em;text-transform:uppercase;white-space:nowrap;box-shadow:0 0 12px rgba(141,255,0,.5)"; document.body.appendChild(b); } if (restante <= DIA_MS) { b.textContent = 'Hoy finaliza la demo de Padel Pulse'; b.style.background = '#8dff00'; b.style.color = '#000'; } else { var d = Math.ceil(restante / DIA_MS); b.textContent = 'Te quedan ' + d + ' días'; } } avisoDias(); setInterval(avisoDias, 60000); });
})();
