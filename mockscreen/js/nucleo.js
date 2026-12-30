/* ============================================================
   Núcleo del prototipo de la agenda digital escolar
   - Estado guardado en localStorage
   - Utilidades y componentes de interfaz (Tailwind)
   - Registro de eventos (outbox simulado) y worker de notificaciones
   - Diseño general (barra lateral, cabecera) y navegación
   ============================================================ */

const LS_KEY = 'agenda-escolar-prototipo-v1';
let S = null;
const UI = { vista: null, params: {}, fecha: null, sinConexion: false, importacion: null };
const VISTAS = {};

const ROLES = {
  padre: 'Padre de familia',
  profesor: 'Profesor',
  regente: 'Regente',
  administrativo: 'Administrativo',
  direccion: 'Dirección',
};

const MENUS = {
  padre: [
    { id: 'inicioPadre', t: 'Mis hijos', i: '🏠' },
    { id: 'avisos', t: 'Avisos', i: '🔔' },
    { id: 'comunicadosPadre', t: 'Comunicados', i: '📨' },
    { id: 'entrevistasPadre', t: 'Entrevistas', i: '🗓️' },
  ],
  profesor: [
    { id: 'listas', t: 'Listas de hoy', i: '✅' },
    { id: 'tareas', t: 'Tareas no hechas', i: '📝' },
    { id: 'comunicados', t: 'Comunicados', i: '📨' },
    { id: 'entrevistasProf', t: 'Entrevistas', i: '🗓️' },
  ],
  regente: [
    { id: 'listas', t: 'Listas de hoy', i: '✅' },
    { id: 'licencias', t: 'Licencias', i: '🩺' },
    { id: 'comunicados', t: 'Comunicados', i: '📨' },
  ],
  administrativo: [
    { id: 'usuarios', t: 'Usuarios internos', i: '👥' },
    { id: 'gestion', t: 'Gestión académica', i: '📆' },
    { id: 'cursos', t: 'Cursos y paralelos', i: '🏫' },
    { id: 'materias', t: 'Materias', i: '📚' },
    { id: 'asignaciones', t: 'Asignación docente', i: '🧑‍🏫' },
    { id: 'horario', t: 'Horario', i: '🕘' },
    { id: 'alumnos', t: 'Alumnos', i: '🎒' },
    { id: 'tutores', t: 'Tutores', i: '👪' },
    { id: 'importar', t: 'Importar Excel', i: '📥' },
    { id: 'configuracion', t: 'Configuración', i: '⚙️' },
    { id: 'comunicados', t: 'Comunicados', i: '📨' },
  ],
  direccion: [
    { id: 'vistaGeneral', t: 'Vista general', i: '📊' },
    { id: 'kardex', t: 'Kardex', i: '🗂️' },
    { id: 'comunicados', t: 'Comunicados', i: '📨' },
  ],
};

/* ---------- Estado ---------- */
function cargar() {
  try { S = JSON.parse(localStorage.getItem(LS_KEY)); } catch (e) { S = null; }
  if (!S || !S.usuarios) { semilla(); guardar(); }
  // Reintento del outbox: eventos que quedaron sin entregar (por ejemplo, si se recargó la página)
  S.eventos.filter(e => e.estado === 'pendiente').forEach(e => procesarEvento(e, true));
  UI.fecha = fechaBase();
}
function guardar() {
  try { localStorage.setItem(LS_KEY, JSON.stringify(S)); }
  catch (e) { toast('No se pudo guardar en el navegador (espacio lleno).', 'error'); }
}
function reiniciarDemo() {
  if (!confirm('¿Reiniciar todos los datos de demostración? Se perderán los cambios hechos.')) return;
  localStorage.removeItem(LS_KEY);
  semilla(); guardar();
  UI.vista = null; UI.params = {}; UI.importacion = null; UI.fecha = fechaBase();
  cerrarModal(); render();
  toast('Datos de demostración restablecidos.', 'exito');
}
function auditar(accion, detalle) {
  S.auditoria.unshift({ fecha: hoy(), hora: horaActual(), usuarioId: S.sesion?.usuarioId || null, accion, detalle });
  if (S.auditoria.length > 300) S.auditoria.length = 300;
}

/* ---------- Utilidades ---------- */
const $ = id => document.getElementById(id);
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const nid = p => p + '-' + Math.random().toString(36).slice(2, 8);
const porId = (arr, id) => arr.find(x => x.id === id);
const z2 = n => String(n).padStart(2, '0');
const isoFecha = d => `${d.getFullYear()}-${z2(d.getMonth() + 1)}-${z2(d.getDate())}`;
const hoy = () => isoFecha(new Date());
const horaActual = () => { const d = new Date(); return `${z2(d.getHours())}:${z2(d.getMinutes())}`; };
const aFecha = f => new Date(f + 'T12:00:00');
const diaSemana = f => aFecha(f).getDay();
function sumarDias(f, n) { const d = aFecha(f); d.setDate(d.getDate() + n); return isoFecha(d); }
function sumarDiasHabiles(f, n) {
  let d = f; const paso = Math.sign(n); let k = Math.abs(n);
  while (k > 0) { d = sumarDias(d, paso); const w = diaSemana(d); if (w !== 0 && w !== 6) k--; }
  return d;
}
/** Hoy si es día hábil; si es fin de semana, el viernes anterior (para que la demo tenga clases). */
function fechaBase() { const w = new Date().getDay(); return w === 6 ? sumarDias(hoy(), -1) : w === 0 ? sumarDias(hoy(), -2) : hoy(); }
const fmtFecha = f => f ? aFecha(f).toLocaleDateString('es-BO', { weekday: 'short', day: 'numeric', month: 'short' }) : '—';
const fmtFechaCorta = f => f ? aFecha(f).toLocaleDateString('es-BO', { day: 'numeric', month: 'short', year: 'numeric' }) : '—';
const fmtFechaLarga = f => aFecha(f).toLocaleDateString('es-BO', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
const fmtFechaHora = s => s ? `${fmtFechaCorta(s.slice(0, 10))} ${s.slice(11)}` : '—';
const DIAS = ['Domingo', 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado'];
const iniciales = n => String(n).split(' ').filter(Boolean).slice(0, 2).map(p => p[0]).join('').toUpperCase();
const quitarTildes = s => s.normalize('NFD').replace(/[̀-ͯ]/g, '');
function datosForm(e) { e.preventDefault(); return Object.fromEntries(new FormData(e.target)); }
function errorEn(id, msg) { const el = $(id); if (el) el.innerHTML = alerta(msg, 'error'); return false; }

/* ---------- Consultas del dominio ---------- */
const usuarioActual = () => S.sesion && porId(S.usuarios, S.sesion.usuarioId);
const alumno = id => porId(S.alumnos, id);
const nombreMateria = id => porId(S.materias, id)?.nombre || '—';
const nombreUsuario = id => porId(S.usuarios, id)?.nombre || '—';
function nombreParalelo(id) {
  const p = porId(S.paralelos, id); if (!p) return '—';
  const c = porId(S.cursos, p.cursoId); return `${c?.nombre || '—'} ${p.nombre}`;
}
const nivelDeParalelo = id => porId(S.cursos, porId(S.paralelos, id)?.cursoId)?.nivelId;
const bloque = id => porId(S.bloques, id);
const etiquetaBloque = id => { const b = bloque(id); return b ? `${b.inicio}–${b.fin}` : '—'; };
const alumnosDeParalelo = pid => S.alumnos.filter(a => a.paraleloId === pid && a.activo).sort((a, b) => a.nombre.localeCompare(b.nombre));
const asignacionVigente = (pid, mid) => S.asignaciones.find(a => a.paraleloId === pid && a.materiaId === mid && !a.hasta);
const profesorDe = (pid, mid) => asignacionVigente(pid, mid)?.profesorId || null;
const paralelosDeProfesor = uid => [...new Set(S.asignaciones.filter(a => a.profesorId === uid && !a.hasta).map(a => a.paraleloId))];
const tutoresDeAlumno = aid => S.vinculos.filter(v => v.alumnoId === aid).map(v => porId(S.tutores, v.tutorId)).filter(Boolean);
const hijosDeTutor = tid => S.vinculos.filter(v => v.tutorId === tid).map(v => alumno(v.alumnoId)).filter(Boolean);
const tutorDeUsuario = uid => S.tutores.find(t => t.usuarioId === uid);
const materiasDeNivel = nid => S.materias.filter(m => m.nivelId === nid && m.activa);
const gestionVigente = () => S.gestiones.find(g => g.vigente);
const periodoDe = f => gestionVigente()?.periodos.find(p => f >= p.inicio && f <= p.fin);
const licenciaVigente = (aid, f) => S.licencias.find(l => l.alumnoId === aid && f >= l.desde && f <= l.hasta);

/** Bloques del horario de una fecha. El profesor solo ve los suyos (evaluación por asignación). */
function bloquesDelDia(f, u) {
  const d = diaSemana(f); if (d === 0 || d === 6) return [];
  return S.horario
    .filter(h => h.dia === d && bloque(h.bloqueId) && (!u || u.rol !== 'profesor' || profesorDe(h.paraleloId, h.materiaId) === u.id))
    .sort((a, b) => bloque(a.bloqueId).inicio.localeCompare(bloque(b.bloqueId).inicio) || nombreParalelo(a.paraleloId).localeCompare(nombreParalelo(b.paraleloId)));
}
const listaDe = (f, h) => S.listas.find(l => l.fecha === f && l.paraleloId === h.paraleloId && l.bloqueId === h.bloqueId);

/** Kardex derivado de asistencia (con correcciones) y tareas no hechas (con anulaciones). */
function kardexAlumno(aid) {
  const items = [];
  S.listas.forEach(l => {
    if (!(aid in l.marcas)) return;
    const cs = S.correcciones.filter(c => c.listaId === l.id && c.alumnoId === aid);
    const original = cs.length ? cs[0].de : l.marcas[aid];
    const actual = l.marcas[aid];
    if (original === 'P' && actual === 'P') return;
    items.push({ id: l.id, fecha: l.fecha, hora: etiquetaBloque(l.bloqueId), materiaId: l.materiaId, tipo: actual, original, correcciones: cs, autorId: l.autorId, origen: 'asistencia' });
  });
  S.tareas.filter(t => t.alumnoId === aid).forEach(t => items.push({
    id: t.id, fecha: t.fecha, hora: '', materiaId: t.materiaId, tipo: 'T', original: 'T', correcciones: [],
    anulado: t.anulado, autorId: t.profesorId, detalle: t.descripcion, origen: 'tareas',
  }));
  return items.sort((a, b) => b.fecha.localeCompare(a.fecha) || b.hora.localeCompare(a.hora));
}
function totalesKardex(items) {
  const t = { F: 0, A: 0, L: 0, T: 0 };
  items.forEach(i => { if (!i.anulado && t[i.tipo] !== undefined) t[i.tipo]++; });
  return t;
}
function lecturaComunicado(c) {
  const tot = c.destinatarios.length;
  const conf = c.destinatarios.filter(d => c.lecturas[d.tutorId]?.confirmado).length;
  const ab = c.destinatarios.filter(d => c.lecturas[d.tutorId]?.abierto).length;
  return { tot, conf, ab, pct: tot ? Math.round((c.requiereConf ? conf : ab) * 100 / tot) : 0 };
}

/* ---------- Componentes de interfaz ---------- */
const INP = 'w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-100 disabled:bg-slate-100';
const BTN = {
  pri: 'bg-indigo-600 text-white hover:bg-indigo-700',
  sec: 'border border-slate-300 bg-white text-slate-700 hover:bg-slate-50',
  peligro: 'bg-rose-600 text-white hover:bg-rose-700',
  exito: 'bg-emerald-600 text-white hover:bg-emerald-700',
  fant: 'text-indigo-700 hover:bg-indigo-50',
};
function btn(texto, accion, v = 'pri', extra = '') {
  return `<button type="button" onclick="${accion}" class="inline-flex items-center gap-1.5 rounded-lg px-3 py-2 text-sm font-medium transition ${BTN[v]} ${extra}">${texto}</button>`;
}
function btnSubmit(texto, form, v = 'pri', extra = '', valor = '') {
  return `<button type="submit" form="${form}" ${valor ? `name="accion" value="${valor}"` : ''} class="inline-flex items-center gap-1.5 rounded-lg px-3 py-2 text-sm font-medium transition ${BTN[v]} ${extra}">${texto}</button>`;
}
const COLORES = {
  gris: 'bg-slate-100 text-slate-700', verde: 'bg-emerald-100 text-emerald-800', rojo: 'bg-rose-100 text-rose-800',
  ambar: 'bg-amber-100 text-amber-800', azul: 'bg-sky-100 text-sky-800', indigo: 'bg-indigo-100 text-indigo-800', violeta: 'bg-violet-100 text-violet-800',
};
const badge = (t, c = 'gris') => `<span class="inline-flex items-center whitespace-nowrap rounded-full px-2 py-0.5 text-xs font-medium ${COLORES[c]}">${t}</span>`;
const TIPOS = {
  P: { t: 'Presente', c: 'verde' }, F: { t: 'Falta', c: 'rojo' }, A: { t: 'Atraso', c: 'ambar' },
  L: { t: 'Licencia', c: 'azul' }, T: { t: 'Tarea no hecha', c: 'violeta' },
};
const badgeTipo = k => TIPOS[k] ? badge(TIPOS[k].t, TIPOS[k].c) : '';
const cu = (...ids) => ids.map(i => `<span class="rounded bg-slate-200 px-1.5 py-0.5 font-mono text-[10px] text-slate-600">${i}</span>`).join(' ');

function encabezado(titulo, sub, cus, acciones = '') {
  return `<div class="mb-6 flex flex-wrap items-end justify-between gap-3">
    <div><div class="mb-1 flex flex-wrap gap-1">${cu(...[].concat(cus || []))}</div>
      <h1 class="text-2xl font-bold text-slate-900">${titulo}</h1>${sub ? `<p class="text-sm text-slate-500">${sub}</p>` : ''}</div>
    <div class="flex flex-wrap items-center gap-2">${acciones}</div></div>`;
}
function tarjeta(titulo, cuerpo, acciones = '', extra = '') {
  return `<section class="rounded-xl border border-slate-200 bg-white shadow-sm ${extra}">
    ${titulo ? `<div class="flex flex-wrap items-center justify-between gap-2 border-b border-slate-100 px-5 py-3"><h2 class="flex flex-wrap items-center gap-2 font-semibold text-slate-800">${titulo}</h2><div class="flex flex-wrap gap-2">${acciones}</div></div>` : ''}
    <div class="p-5">${cuerpo}</div></section>`;
}
function tabla(cab, filas, vacio = 'Sin registros.', id = '') {
  if (!filas.length) return `<p class="py-6 text-center text-sm text-slate-500">${vacio}</p>`;
  return `<div class="overflow-x-auto"><table ${id ? `id="${id}"` : ''} class="w-full text-sm">
    <thead><tr class="border-b border-slate-200 text-left text-xs uppercase tracking-wide text-slate-500">${cab.map(c => `<th class="px-3 py-2 font-medium">${c}</th>`).join('')}</tr></thead>
    <tbody>${filas.map(f => `<tr ${f.attrs || ''} class="border-b border-slate-100 last:border-0 hover:bg-slate-50/70">${(f.celdas || f).map(c => `<td class="px-3 py-2.5 align-top">${c}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`;
}
function campo(l, c, ayuda = '') {
  return `<label class="block"><span class="mb-1 block text-sm font-medium text-slate-700">${l}</span>${c}${ayuda ? `<span class="mt-1 block text-xs text-slate-500">${ayuda}</span>` : ''}</label>`;
}
function alerta(texto, tipo = 'info', extra = '') {
  const e = {
    info: 'border-sky-200 bg-sky-50 text-sky-900', exito: 'border-emerald-200 bg-emerald-50 text-emerald-900',
    error: 'border-rose-200 bg-rose-50 text-rose-900', aviso: 'border-amber-200 bg-amber-50 text-amber-900',
  }[tipo];
  return `<div class="rounded-lg border px-4 py-3 text-sm ${e} ${extra}">${texto}</div>`;
}
function kpi(t, v, sub = '', c = 'indigo') {
  const col = { indigo: 'text-indigo-700', verde: 'text-emerald-700', rojo: 'text-rose-700', ambar: 'text-amber-700', azul: 'text-sky-700', violeta: 'text-violet-700', gris: 'text-slate-700' }[c];
  return `<div class="rounded-xl border border-slate-200 bg-white p-4 shadow-sm"><div class="text-xs font-medium uppercase tracking-wide text-slate-500">${t}</div><div class="mt-1 text-2xl font-bold ${col}">${v}</div>${sub ? `<div class="text-xs text-slate-500">${sub}</div>` : ''}</div>`;
}
function barra(pct) {
  const c = pct >= 80 ? 'bg-emerald-500' : pct >= 50 ? 'bg-amber-500' : 'bg-rose-500';
  return `<div class="flex items-center gap-2"><div class="h-2 w-24 overflow-hidden rounded-full bg-slate-100"><div class="h-full ${c}" style="width:${pct}%"></div></div><span class="text-xs text-slate-600">${pct}%</span></div>`;
}
function vacio(icono, texto) { return `<div class="py-10 text-center"><div class="text-4xl">${icono}</div><p class="mt-2 text-sm text-slate-500">${texto}</p></div>`; }
function logoHTML(cls) {
  if (S.colegio.logo) return `<img src="${S.colegio.logo}" alt="Logo" class="${cls} shrink-0 rounded-lg bg-white object-contain">`;
  return `<div class="${cls} grid shrink-0 place-items-center rounded-lg bg-gradient-to-br from-amber-400 to-orange-500 font-bold text-white">${iniciales(S.colegio.nombre.replace(/^Unidad Educativa\s+/i, ''))}</div>`;
}
function buscador(tid, ph, extra = '') {
  return `<div class="mb-4 flex flex-wrap gap-2"><input id="${tid}-q" oninput="filtrarTabla('${tid}')" placeholder="${ph}" class="${INP} sm:max-w-xs">${extra}</div>`;
}
function filtrarTabla(tid) {
  const q = ($(tid + '-q')?.value || '').toLowerCase().trim();
  const g = $(tid + '-g')?.value || '';
  document.querySelectorAll(`#${tid} tbody tr`).forEach(tr => {
    const ok = (!q || (tr.dataset.filtro || '').includes(q)) && (!g || tr.dataset.grupo === g);
    tr.style.display = ok ? '' : 'none';
  });
}

/* ---------- Modal y notificaciones emergentes ---------- */
function modal(titulo, cuerpo, pie = '', ancho = 'max-w-lg') {
  $('modal').innerHTML = `<div class="fixed inset-0 z-40 flex items-start justify-center overflow-y-auto bg-slate-900/50 p-4 pt-12" onclick="if(event.target===this)cerrarModal()">
    <div class="w-full ${ancho} rounded-2xl bg-white shadow-xl">
      <div class="flex items-center justify-between gap-3 border-b px-5 py-3"><h3 class="font-semibold">${titulo}</h3><button onclick="cerrarModal()" class="text-2xl leading-none text-slate-400 hover:text-slate-700">×</button></div>
      <div class="p-5">${cuerpo}</div>
      ${pie ? `<div class="flex flex-wrap justify-end gap-2 rounded-b-2xl border-t bg-slate-50 px-5 py-3">${pie}</div>` : ''}
    </div></div>`;
}
function cerrarModal() { $('modal').innerHTML = ''; }

function toast(msg, tipo = 'info') {
  const est = {
    info: 'bg-slate-800 text-white', exito: 'bg-emerald-600 text-white', error: 'bg-rose-600 text-white',
    push: 'border border-slate-200 bg-white text-slate-800',
  }[tipo];
  const el = document.createElement('div');
  el.className = `pointer-events-auto w-80 rounded-xl px-4 py-3 text-sm shadow-lg transition-opacity duration-300 ${est}`;
  el.innerHTML = tipo === 'push'
    ? `<div class="mb-1 flex items-center gap-2 text-xs text-slate-500"><span class="grid h-5 w-5 place-items-center rounded bg-indigo-600 text-[9px] font-bold text-white">AE</span>Agenda Escolar · ahora</div>${msg}`
    : msg;
  $('toasts').appendChild(el);
  setTimeout(() => { el.style.opacity = '0'; setTimeout(() => el.remove(), 300); }, tipo === 'push' ? 5500 : 3800);
}

/* ============================================================
   Registro de eventos (outbox) y worker de notificaciones
   ============================================================ */
const CONSUMIDORES = {
  FaltaRegistrada: ['kardex', 'notificaciones'], AtrasoRegistrado: ['kardex', 'notificaciones'],
  TareaNoHechaRegistrada: ['kardex', 'notificaciones'], AsistenciaCorregida: ['kardex', 'notificaciones'],
  TareaNoHechaAnulada: ['kardex', 'notificaciones'], ComunicadoPublicado: ['notificaciones'],
  EntrevistaPropuesta: ['notificaciones'], EntrevistaConfirmada: ['notificaciones'], ReunionSolicitada: ['notificaciones'],
  AlumnoActualizado: ['asistencia', 'notificaciones'], TutorVinculado: ['notificaciones'],
};
const PROPUESTOS = ['TareaNoHechaAnulada', 'ReunionSolicitada'];

/** Publica un evento en el registro (misma "transacción" que el dato) y lo entrega en segundo plano. */
function publicar(nombre, datos, op = {}) {
  const ev = { id: nid('ev'), nombre, datos, fecha: op.fecha || hoy(), hora: op.hora || horaActual(), estado: 'pendiente', consumidores: CONSUMIDORES[nombre] || [] };
  S.eventos.unshift(ev);
  if (S.eventos.length > 250) S.eventos.length = 250;
  if (op.silencioso) { procesarEvento(ev, true); return ev; }
  guardar();
  setTimeout(() => { procesarEvento(ev, false); guardar(); actualizarCampana(); }, 700);
  return ev;
}
function procesarEvento(ev, silencioso) {
  const fn = MANEJADORES[ev.nombre];
  const msg = fn ? fn(ev.datos, ev) : null;
  ev.estado = 'entregado';
  if (!silencioso && msg) toast(msg, 'push');
}
function canalesTutor(t) {
  const c = [];
  if (S.dispositivos.some(d => d.tutorId === t.id)) c.push('push');
  if (t.correo) c.push('correo');
  return c;
}
function crearAviso(o) {
  const a = { id: nid('av'), leido: false, canales: ['push', 'correo'], ...o, fecha: o.fecha || hoy(), hora: o.hora || horaActual() };
  S.avisos.unshift(a);
  return a;
}
/** Avisos directos (sin evento de dominio), con el mismo retardo que el worker. */
function notificar(avisos, msg) {
  setTimeout(() => { avisos.forEach(crearAviso); guardar(); actualizarCampana(); if (msg) toast(msg, 'push'); }, 700);
}

const MANEJADORES = {
  FaltaRegistrada: d => avisoIncidencia(d, 'F'),
  AtrasoRegistrado: d => avisoIncidencia(d, 'A'),
  TareaNoHechaRegistrada: d => avisoIncidencia(d, 'T'),
  AsistenciaCorregida: d => avisoCorreccion(d),
  TareaNoHechaAnulada: d => avisoCorreccion(d),
  ComunicadoPublicado: d => {
    const c = porId(S.comunicados, d.comunicadoId); if (!c) return null;
    const dest = c.destinatarios.filter(x => !d.soloTutores || d.soloTutores.includes(x.tutorId));
    let push = 0;
    dest.forEach(x => {
      const t = porId(S.tutores, x.tutorId); if (!t) return;
      const canales = canalesTutor(t); if (canales.includes('push')) push++;
      crearAviso({
        usuarioId: t.usuarioId, alumnoId: x.alumnoIds[0], categoria: 'comunicado',
        titulo: `${d.reenvio ? 'Recordatorio' : 'Nuevo comunicado'}: ${c.titulo}`,
        texto: `De ${nombreUsuario(c.emisorId)}.${c.requiereConf ? ' Requiere confirmación de lectura.' : ''}`,
        ref: c.id, canales, fecha: d.fecha, hora: d.hora,
      });
    });
    return `<b>📨 ${esc(c.titulo)}</b><br>${d.reenvio ? 'Recordatorio' : 'Aviso'} enviado por lotes a ${dest.length} tutor(es) · ${push} por push.`;
  },
  EntrevistaPropuesta: d => {
    const e = porId(S.entrevistas, d.entrevistaId); if (!e) return null;
    const a = alumno(e.alumnoId); const ts = tutoresDeAlumno(e.alumnoId);
    ts.forEach(t => crearAviso({
      usuarioId: t.usuarioId, alumnoId: e.alumnoId, categoria: 'entrevista', titulo: 'Propuesta de entrevista',
      texto: `${nombreUsuario(e.profesorId)} propone reunirse el ${fmtFecha(e.fecha)} a las ${e.hora} en ${e.lugar}. Motivo: ${e.motivo}`,
      ref: e.id, canales: canalesTutor(t), fecha: d.fecha, hora: d.hora,
    }));
    return `<b>🗓️ Propuesta de entrevista</b><br>Aviso enviado a ${ts.length} tutor(es) de ${esc(a?.nombre)}.`;
  },
  EntrevistaConfirmada: d => {
    const e = porId(S.entrevistas, d.entrevistaId); if (!e) return null;
    const t = porId(S.tutores, d.tutorId);
    crearAviso({
      usuarioId: e.profesorId, alumnoId: e.alumnoId, categoria: 'entrevista', titulo: 'Entrevista confirmada',
      texto: `${t?.nombre || 'El tutor'} confirmó la entrevista del ${fmtFecha(e.fecha)} a las ${e.hora} (${alumno(e.alumnoId)?.nombre}).`, ref: e.id,
    });
    return `<b>🗓️ Entrevista confirmada</b><br>Aviso enviado a ${esc(nombreUsuario(e.profesorId))}.`;
  },
  ReunionSolicitada: d => {
    const e = porId(S.entrevistas, d.entrevistaId); if (!e) return null;
    const t = porId(S.tutores, e.tutorId);
    crearAviso({
      usuarioId: e.profesorId, alumnoId: e.alumnoId, categoria: 'entrevista', titulo: 'Nueva solicitud de reunión',
      texto: `${t?.nombre} (tutor de ${alumno(e.alumnoId)?.nombre}) solicita una reunión. Motivo: ${e.motivo}`, ref: e.id, fecha: d.fecha, hora: d.hora,
    });
    return `<b>🗓️ Solicitud de reunión</b><br>Aviso enviado a ${esc(nombreUsuario(e.profesorId))}.`;
  },
};

/** CU-27: aviso inmediato; agrupa en un resumen si el alumno ya tuvo avisos ese día. */
function avisoIncidencia(d, tipo) {
  const al = alumno(d.alumnoId); if (!al) return null;
  const etiqueta = TIPOS[tipo].t;
  const item = `${etiqueta} en ${nombreMateria(d.materiaId)}${d.bloque ? ` (${d.bloque})` : ''}`;
  const tutores = tutoresDeAlumno(al.id);
  if (!tutores.length) return `⚠️ ${esc(al.nombre)} no tiene tutores vinculados: no se envió aviso.`;
  let push = 0, correo = 0, resumenes = 0;
  tutores.forEach(t => {
    const previos = S.avisos.filter(a => a.usuarioId === t.usuarioId && a.alumnoId === al.id && a.fecha === d.fecha && a.categoria === 'incidencia');
    const canales = canalesTutor(t);
    if (canales.includes('push')) push++;
    if (canales.includes('correo')) correo++;
    const resumen = previos.length > 0;
    if (resumen) resumenes++;
    const items = resumen ? [...new Set(previos.flatMap(p => p.items || []))].concat(item) : [item];
    crearAviso({
      usuarioId: t.usuarioId, alumnoId: al.id, categoria: 'incidencia', tipo, items, resumen, ref: d.ref, canales, fecha: d.fecha, hora: d.hora,
      titulo: resumen ? `Resumen del día de ${al.nombre}` : `${etiqueta} de ${al.nombre}`,
      texto: resumen
        ? `${items.length} incidencias el ${fmtFecha(d.fecha)}: ${items.join(' · ')}.`
        : `Se registró ${etiqueta.toLowerCase()} de ${al.nombre} en ${nombreMateria(d.materiaId)} el ${fmtFecha(d.fecha)}${d.detalle ? `: ${d.detalle}` : ''}.`,
    });
  });
  return `<b>${etiqueta}: ${esc(al.nombre)}</b>${resumenes ? ' · resumen agrupado' : ''}<br>Aviso a ${tutores.length} tutor(es): ${push} por push, ${correo} por correo.`;
}

/** CU-28: aviso de corrección. Si el aviso original no se envió, no hay corrección que enviar. */
function avisoCorreccion(d) {
  const al = alumno(d.alumnoId); if (!al) return null;
  const originales = S.avisos.filter(a => a.categoria === 'incidencia' && a.ref === d.ref);
  if (!originales.length) {
    if (d.a === 'F' || d.a === 'A') return avisoIncidencia({ ...d }, d.a);
    return null;
  }
  const usuarios = [...new Set(originales.map(a => a.usuarioId))];
  const texto = d.anulacion
    ? `La tarea no hecha de ${nombreMateria(d.materiaId)} del ${fmtFecha(d.fecha)} fue anulada. Motivo: ${d.motivo}.`
    : `La ${TIPOS[d.de].t.toLowerCase()} de ${nombreMateria(d.materiaId)} del ${fmtFecha(d.fecha)} fue corregida a ${TIPOS[d.a].t.toLowerCase()}. Motivo: ${d.motivo}.`;
  usuarios.forEach(uid => {
    const t = S.tutores.find(x => x.usuarioId === uid);
    crearAviso({ usuarioId: uid, alumnoId: al.id, categoria: 'correccion', titulo: `Corrección: ${al.nombre}`, texto, ref: d.ref, canales: t ? canalesTutor(t) : [], fecha: d.fechaAviso, hora: d.horaAviso });
  });
  return `<b>↩️ Aviso de corrección: ${esc(al.nombre)}</b><br>Enviado a ${usuarios.length} tutor(es).`;
}

/* ---------- Avisos del usuario (campana) ---------- */
const avisosNoLeidos = uid => S.avisos.filter(a => a.usuarioId === uid && !a.leido).length;
function actualizarCampana() {
  const u = usuarioActual(); const el = $('campana-n'); if (!u || !el) return;
  const n = avisosNoLeidos(u.id); el.textContent = n; el.classList.toggle('hidden', !n);
}
function abrirCampana() {
  const u = usuarioActual();
  if (u.rol === 'padre') return ir('avisos');
  const lista = S.avisos.filter(a => a.usuarioId === u.id).slice(0, 30);
  modal('Mis avisos', lista.length ? `<div class="space-y-2">${lista.map(tarjetaAviso).join('')}</div>` : vacio('🔕', 'No tienes avisos.'), '', 'max-w-xl');
  lista.forEach(a => a.leido = true); guardar(); actualizarCampana();
}
function tarjetaAviso(a) {
  const ic = { incidencia: '⚠️', correccion: '↩️', comunicado: '📨', entrevista: '🗓️' }[a.categoria] || '🔔';
  return `<div class="flex gap-3 rounded-xl border ${a.leido ? 'border-slate-200 bg-white' : 'border-indigo-200 bg-indigo-50/60'} p-3">
    <div class="text-xl">${ic}</div><div class="min-w-0 flex-1">
      <div class="flex flex-wrap items-center gap-2"><span class="font-medium text-slate-800">${esc(a.titulo)}</span>
        ${a.resumen ? badge('Resumen agrupado', 'violeta') : ''}${a.categoria === 'correccion' ? badge('Corrección', 'azul') : ''}
        ${a.categoria === 'incidencia' && !a.resumen ? badgeTipo(a.tipo) : ''}${a.leido ? '' : badge('Nuevo', 'indigo')}</div>
      <p class="text-sm text-slate-600">${esc(a.texto)}</p>
      <div class="mt-1 flex flex-wrap gap-3 text-xs text-slate-400"><span>${fmtFecha(a.fecha)} · ${a.hora}</span>${(a.canales || []).map(c => c === 'push' ? '<span>📱 Push</span>' : '<span>✉️ Correo</span>').join('')}</div>
    </div></div>`;
}

/* ---------- Registro de eventos (vista técnica) ---------- */
function resumenEvento(e) {
  const d = e.datos; const al = d.alumnoId && alumno(d.alumnoId);
  const partes = [al && al.nombre, d.materiaId && nombreMateria(d.materiaId),
    d.anulacion ? 'anulada' : d.de && d.a ? `${TIPOS[d.de]?.t} → ${TIPOS[d.a]?.t}` : null, d.titulo, d.texto];
  return esc(partes.filter(Boolean).join(' · '));
}
function verEventos() {
  const filas = S.eventos.slice(0, 80).map(e => [
    `<span class="whitespace-nowrap font-mono text-xs">${fmtFecha(e.fecha)} ${e.hora}</span>`,
    `<span class="font-mono text-xs font-semibold text-indigo-700">${e.nombre}</span>${PROPUESTOS.includes(e.nombre) ? ' ' + badge('propuesto', 'ambar') : ''}`,
    `<span class="text-xs">${resumenEvento(e)}</span>`,
    `<span class="text-xs">${e.consumidores.join(', ') || '—'}</span>`,
    e.estado === 'entregado' ? badge('Entregado', 'verde') : badge('Pendiente', 'ambar'),
  ]);
  modal('Registro de eventos (outbox)', `<p class="mb-3 text-sm text-slate-500">Cada módulo publica sus eventos en la misma transacción en la que guarda el dato. El worker los entrega a los módulos que escuchan; si algo falla, el evento queda aquí y se reintenta.</p>${tabla(['Fecha', 'Evento', 'Detalle', 'Consumidores', 'Estado'], filas, 'Aún no hay eventos.')}`, '', 'max-w-5xl');
}

/* ============================================================
   Diseño general y navegación
   ============================================================ */
function render() {
  const app = $('app');
  if (!S.sesion) { app.innerHTML = vistaLogin(); document.title = 'Iniciar sesión · Agenda escolar'; return; }
  const u = usuarioActual();
  if (!u || !u.activo) { S.sesion = null; guardar(); return render(); }
  if (u.estado === 'pendiente') { app.innerHTML = vistaActivacion(u); return; }
  const menu = MENUS[u.rol];
  let v = VISTAS[UI.vista];
  if (!v || !menu.some(m => m.id === (v.menu || UI.vista))) { UI.vista = menu[0].id; UI.params = {}; v = VISTAS[UI.vista]; }
  let contenido;
  try { contenido = v.render(UI.params || {}); }
  catch (err) { console.error(err); contenido = alerta('Error al mostrar la vista: ' + esc(err.message), 'error'); }
  app.innerHTML = layout(u, menu, v.menu || UI.vista, contenido);
  document.title = `${v.titulo} · Agenda escolar`;
}
function ir(vista, params = {}) {
  UI.vista = vista; UI.params = params; cerrarModal(); render(); window.scrollTo(0, 0);
}
function layout(u, menu, activo, contenido) {
  const nav = menu.map(m => `<button onclick="ir('${m.id}')" class="flex shrink-0 items-center gap-3 whitespace-nowrap rounded-lg px-3 py-2 text-left text-sm ${m.id === activo ? 'bg-white/10 font-medium text-white' : 'text-slate-300 hover:bg-white/5 hover:text-white'}"><span class="w-5 text-center">${m.i}</span>${m.t}</button>`).join('');
  const enlace = S.enlace.activo
    ? `<a href="${esc(S.enlace.url)}" target="_blank" rel="noopener" title="CU-17 · Abrir el enlace externo" class="flex items-center gap-3 rounded-lg px-3 py-2 text-sm text-amber-200 hover:bg-white/5"><span class="w-5 text-center">🔗</span><span class="truncate">${esc(S.enlace.texto)}</span><span class="ml-auto">↗</span></a>` : '';
  const herramientas = `<button onclick="verEventos()" class="flex w-full items-center gap-3 rounded-lg px-3 py-2 text-left text-sm text-slate-400 hover:bg-white/5 hover:text-white"><span class="w-5 text-center">🧾</span>Registro de eventos</button>
    <button onclick="reiniciarDemo()" class="flex w-full items-center gap-3 rounded-lg px-3 py-2 text-left text-sm text-slate-400 hover:bg-white/5 hover:text-white"><span class="w-5 text-center">↺</span>Reiniciar datos demo</button>`;
  const n = avisosNoLeidos(u.id);
  const canal = ['padre', 'profesor', 'regente'].includes(u.rol) ? 'App' : 'Panel web';
  return `<div class="min-h-screen md:flex">
    <aside class="bg-slate-900 text-slate-200 md:fixed md:inset-y-0 md:flex md:w-64 md:flex-col">
      <div class="flex items-center gap-3 border-b border-white/10 px-4 py-4">${logoHTML('h-10 w-10 text-sm')}
        <div class="min-w-0"><div class="truncate text-sm font-semibold text-white">${esc(S.colegio.nombre)}</div><div class="text-xs text-slate-400">Agenda escolar · ${canal}</div></div></div>
      <nav class="flex gap-1 overflow-x-auto p-3 md:flex-1 md:flex-col md:overflow-y-auto">${nav}</nav>
      <div class="hidden space-y-1 border-t border-white/10 p-3 md:block">${enlace}${herramientas}</div>
    </aside>
    <div class="min-w-0 flex-1 md:pl-64">
      <header class="sticky top-0 z-30 flex items-center justify-between gap-3 border-b border-slate-200 bg-white/90 px-4 py-3 backdrop-blur md:px-8">
        <div class="hidden text-sm text-slate-500 sm:block">Hoy: <b class="font-medium text-slate-700">${fmtFechaLarga(hoy())}</b></div>
        <div class="ml-auto flex items-center gap-2">
          <button onclick="abrirCampana()" class="relative rounded-full p-2 text-lg hover:bg-slate-100" title="Avisos">🔔<span id="campana-n" class="absolute -right-0.5 -top-0.5 min-w-[1.1rem] rounded-full bg-rose-600 px-1 text-center text-[10px] font-bold leading-[1.1rem] text-white ${n ? '' : 'hidden'}">${n}</span></button>
          <div class="hidden text-right leading-tight sm:block"><div class="text-sm font-medium">${esc(u.nombre)}</div><div class="text-xs text-slate-500">${ROLES[u.rol]}</div></div>
          <div class="grid h-9 w-9 place-items-center rounded-full bg-indigo-100 text-sm font-semibold text-indigo-700">${iniciales(u.nombre)}</div>
          <button onclick="abrirCambiarClave()" title="Cambiar contraseña (CU-04)" class="rounded-lg p-2 hover:bg-slate-100">🔑</button>
          ${btn('Salir', 'cerrarSesion()', 'sec', '!py-1.5')}
        </div>
      </header>
      <main class="mx-auto max-w-6xl p-4 md:p-8">${contenido}</main>
      <div class="space-y-1 bg-slate-900 p-3 md:hidden">${enlace}${herramientas}</div>
    </div></div>`;
}
function tarjetaAccesoRapido(ic, t, sub, accion) {
  return `<button onclick="${accion}" class="flex items-center gap-4 rounded-2xl border border-slate-200 bg-white p-5 text-left shadow-sm transition hover:border-indigo-300 hover:shadow"><span class="text-3xl">${ic}</span><span><span class="block font-semibold">${t}</span><span class="text-sm text-slate-500">${sub}</span></span></button>`;
}

function iniciar() { cargar(); render(); }
