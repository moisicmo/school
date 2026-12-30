/* ============================================================
   Comunicados (emisores y dirección)
   CU-30 Redactar y enviar un comunicado · CU-32 Consultar quién leyó
   ============================================================ */

Object.assign(VISTAS, {
  comunicados: { titulo: 'Comunicados', render: vComunicados },
  comunicadoDetalle: { titulo: 'Lectura del comunicado', render: vComunicadoDetalle, menu: 'comunicados' },
});

const puedeEmitir = u => ['profesor', 'regente', 'administrativo'].includes(u.rol);

/** Alcance de destinatarios: un profesor solo ve sus cursos y sus alumnos. */
function alcanceDestinos(u) {
  const pars = u.rol === 'profesor' ? paralelosDeProfesor(u.id) : S.paralelos.map(p => p.id);
  const niveles = u.rol === 'profesor' ? [] : S.niveles;
  return { pars, niveles };
}
function resolverDestinatarios(dest) {
  const alumnos = new Set();
  dest.forEach(d => {
    const [tipo, id] = d.split(':');
    if (tipo === 'nivel') S.paralelos.filter(p => nivelDeParalelo(p.id) === id).forEach(p => alumnosDeParalelo(p.id).forEach(a => alumnos.add(a.id)));
    if (tipo === 'paralelo') alumnosDeParalelo(id).forEach(a => alumnos.add(a.id));
    if (tipo === 'alumno') alumnos.add(id);
  });
  const mapa = {};
  alumnos.forEach(aid => tutoresDeAlumno(aid).forEach(t => { (mapa[t.id] = mapa[t.id] || []).push(aid); }));
  return Object.entries(mapa).map(([tutorId, alumnoIds]) => ({ tutorId, alumnoIds }));
}
function textoDestino(dest) {
  return dest.map(d => {
    const [tipo, id] = d.split(':');
    return tipo === 'nivel' ? `Todo ${porId(S.niveles, id)?.nombre}` : tipo === 'paralelo' ? nombreParalelo(id) : alumno(id)?.nombre;
  }).join(', ');
}

function vComunicados() {
  const u = usuarioActual(); const emite = puedeEmitir(u);
  const cs = S.comunicados.filter(c => u.rol === 'direccion' ? c.estado === 'enviado' : c.emisorId === u.id)
    .sort((a, b) => ((b.fecha || '9999') + (b.hora || '')).localeCompare((a.fecha || '9999') + (a.hora || '')));
  const items = cs.map(c => {
    const r = lecturaComunicado(c);
    return `<div class="rounded-xl border border-slate-200 bg-white p-4 shadow-sm">
      <div class="flex flex-wrap items-start justify-between gap-2"><div class="min-w-0">
        <div class="font-semibold">${esc(c.titulo)}</div>
        <div class="text-xs text-slate-500">${u.rol === 'direccion' ? esc(nombreUsuario(c.emisorId)) + ' · ' : ''}Para: ${esc(c.destinoTexto)} · ${c.fecha ? `${fmtFecha(c.fecha)} ${c.hora}` : 'sin enviar'}</div></div>
        ${c.estado === 'borrador' ? badge('Borrador', 'gris') : c.requiereConf ? badge('Requiere confirmación', 'indigo') : badge('Informativo', 'gris')}</div>
      ${c.estado === 'enviado'
        ? `<div class="mt-3 flex flex-wrap items-center justify-between gap-3"><div class="text-sm text-slate-600">${c.requiereConf ? `${r.conf} de ${r.tot} confirmaron` : `${r.ab} de ${r.tot} lo abrieron`}</div>${barra(r.pct)}</div>
           <div class="mt-3">${btn('Ver quién leyó', `ir('comunicadoDetalle',{id:'${c.id}'})`, 'sec', '!py-1')}</div>`
        : `<div class="mt-3 flex gap-2">${btn('Editar y enviar', `formComunicado('${c.id}')`, 'sec', '!py-1')}${btn('Eliminar', `eliminarBorrador('${c.id}')`, 'fant', '!py-1 !text-rose-600')}</div>`}
    </div>`;
  }).join('');
  return encabezado('Comunicados', emite ? 'Redacta comunicados para los tutores y sigue quién los leyó.' : 'Todos los comunicados enviados y su lectura.', emite ? ['CU-30', 'CU-32'] : 'CU-32', emite ? btn('+ Nuevo comunicado', 'formComunicado()') : '')
    + (items ? `<div class="grid gap-3 lg:grid-cols-2">${items}</div>` : tarjeta('', vacio('📭', 'Aún no hay comunicados.')));
}

function formComunicado(id) {
  const u = usuarioActual(); const c = id ? porId(S.comunicados, id) : null;
  const sel = c?.dest || [];
  const { pars, niveles } = alcanceDestinos(u);
  const chk = (v, t, extra = '') => `<label class="flex cursor-pointer items-center gap-2 rounded-md px-2 py-1 text-sm hover:bg-slate-50 ${extra}"><input type="checkbox" name="dest" value="${v}" ${sel.includes(v) ? 'checked' : ''} class="rounded"> ${t}</label>`;
  const destinos = (niveles.length ? `<div class="mb-2"><div class="px-2 text-xs font-semibold uppercase text-slate-400">Niveles</div>${niveles.map(n => chk('nivel:' + n.id, `Todo ${esc(n.nombre)}`)).join('')}</div>` : '')
    + `<div class="mb-2"><div class="px-2 text-xs font-semibold uppercase text-slate-400">Cursos</div>${pars.map(p => chk('paralelo:' + p, esc(nombreParalelo(p)))).join('')}</div>`
    + pars.map(p => `<details class="mb-1"><summary class="cursor-pointer px-2 text-xs font-semibold uppercase text-slate-400">Alumnos de ${esc(nombreParalelo(p))}</summary>${alumnosDeParalelo(p).map(a => chk('alumno:' + a.id, esc(a.nombre), 'ml-3')).join('')}</details>`).join('');
  modal(c ? 'Editar comunicado' : 'Nuevo comunicado', `<div class="mb-3">${cu('CU-30')}</div>
    <form id="f-com" onsubmit="return guardarComunicado(event,'${id || ''}')" class="grid gap-4 md:grid-cols-[16rem_1fr]">
      <div><div class="mb-1 text-sm font-medium text-slate-700">Destinatarios</div>
        <div class="max-h-80 overflow-y-auto rounded-lg border border-slate-200 p-2">${destinos}</div>
        <p class="mt-1 text-xs text-slate-500">${u.rol === 'profesor' ? 'Solo tus cursos y alumnos.' : 'Elige un nivel, cursos o un grupo de alumnos.'}</p></div>
      <div class="space-y-3">
        ${campo('Título', `<input name="titulo" required value="${esc(c?.titulo || '')}" class="${INP}">`)}
        ${campo('Texto', `<textarea name="texto" required rows="7" class="${INP}">${esc(c?.texto || '')}</textarea>`)}
        ${campo('Adjuntos', `<input name="adjuntos" type="file" multiple class="block w-full text-sm file:mr-3 file:rounded-lg file:border-0 file:bg-indigo-50 file:px-3 file:py-2 file:text-indigo-700">`, c?.adjuntos.length ? `Actuales: ${c.adjuntos.map(esc).join(', ')}` : 'Opcional. En el prototipo solo se guarda el nombre del archivo.')}
        <label class="flex items-center gap-2 text-sm"><input type="checkbox" name="requiereConf" ${!c || c.requiereConf ? 'checked' : ''} class="rounded"> Requiere confirmación de lectura</label>
        <div id="com-error"></div>
      </div></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Guardar borrador', 'f-com', 'sec', '', 'borrador') + btnSubmit('📨 Enviar', 'f-com', 'pri', '', 'enviar'), 'max-w-3xl');
}
function guardarComunicado(e, id) {
  e.preventDefault();
  const u = usuarioActual(); const fd = new FormData(e.target);
  const accion = e.submitter?.value || 'enviar';
  const dest = fd.getAll('dest');
  // Verificación de alcance en el servidor
  const { pars, niveles } = alcanceDestinos(u);
  const fuera = dest.filter(d => { const [t, x] = d.split(':'); return t === 'nivel' ? !niveles.some(n => n.id === x) : t === 'paralelo' ? !pars.includes(x) : !pars.includes(alumno(x)?.paraleloId); });
  if (fuera.length) return errorEn('com-error', 'Hay destinatarios fuera de tu alcance.');
  if (accion === 'enviar' && !dest.length) return errorEn('com-error', 'Elige al menos un destinatario.');
  const destinatarios = resolverDestinatarios(dest);
  if (accion === 'enviar' && !destinatarios.length) return errorEn('com-error', 'Los destinatarios elegidos no tienen tutores vinculados.');
  const nuevos = fd.getAll('adjuntos').filter(f => f && f.name).map(f => f.name);
  let c = id ? porId(S.comunicados, id) : null;
  const datos = {
    titulo: String(fd.get('titulo')).trim(), texto: String(fd.get('texto')).trim(), dest, destinoTexto: textoDestino(dest) || '—',
    requiereConf: !!fd.get('requiereConf'), adjuntos: nuevos.length ? nuevos : (c?.adjuntos || []),
  };
  if (!c) { c = { id: nid('com'), emisorId: u.id, estado: 'borrador', fecha: null, hora: null, destinatarios: [], lecturas: {} }; S.comunicados.push(c); }
  Object.assign(c, datos);
  if (accion === 'enviar') {
    Object.assign(c, { estado: 'enviado', fecha: hoy(), hora: horaActual(), destinatarios });
    publicar('ComunicadoPublicado', { comunicadoId: c.id, titulo: c.titulo });
    auditar('Envío de comunicado', c.titulo);
    toast(`Comunicado enviado a ${destinatarios.length} tutor(es).`, 'exito');
  } else {
    auditar('Borrador de comunicado', c.titulo);
    toast('Borrador guardado. Puedes enviarlo más tarde.', 'exito');
  }
  guardar(); cerrarModal(); render();
  return false;
}
function eliminarBorrador(id) {
  if (!confirm('¿Eliminar este borrador?')) return;
  S.comunicados = S.comunicados.filter(c => c.id !== id);
  guardar(); render(); toast('Borrador eliminado.', 'exito');
}

function vComunicadoDetalle(p) {
  const u = usuarioActual(); const c = porId(S.comunicados, p.id);
  const volver = btn('← Comunicados', "ir('comunicados')", 'sec');
  if (!c) return encabezado('Comunicado', '', 'CU-32', volver) + alerta('El comunicado no existe.', 'error');
  if (c.emisorId !== u.id && u.rol !== 'direccion') return encabezado('Comunicado', '', 'CU-32', volver) + alerta('Solo el emisor o la dirección pueden ver las lecturas.', 'error');
  const r = lecturaComunicado(c);
  const pendientes = c.destinatarios.filter(d => !(c.requiereConf ? c.lecturas[d.tutorId]?.confirmado : c.lecturas[d.tutorId]?.abierto));
  const filas = c.destinatarios.map(d => {
    const t = porId(S.tutores, d.tutorId); const l = c.lecturas[d.tutorId] || {};
    const estado = l.confirmado ? badge('Confirmó', 'verde') : l.abierto ? badge(c.requiereConf ? 'Abrió, sin confirmar' : 'Leído', c.requiereConf ? 'ambar' : 'verde') : badge('Pendiente', 'gris');
    return {
      attrs: `data-filtro="${esc((t?.nombre + ' ' + d.alumnoIds.map(a => alumno(a)?.nombre).join(' ')).toLowerCase())}"`,
      celdas: [esc(t?.nombre), d.alumnoIds.map(a => `<div>${esc(alumno(a)?.nombre)} <span class="text-xs text-slate-400">${esc(nombreParalelo(alumno(a)?.paraleloId))}</span></div>`).join(''), estado,
        `<span class="text-xs text-slate-500">${l.confirmado ? fmtFechaHora(l.confirmado) : l.abierto ? `abierto ${fmtFechaHora(l.abierto)}` : '—'}</span>`],
    };
  });
  return encabezado(esc(c.titulo), `De ${esc(nombreUsuario(c.emisorId))} · para ${esc(c.destinoTexto)} · ${fmtFecha(c.fecha)} ${c.hora}`, 'CU-32',
    volver + (pendientes.length ? btn(`🔁 Reenviar a ${pendientes.length} pendiente(s)`, `reenviarPendientes('${c.id}')`) : ''))
    + `<div class="mb-4 grid gap-3 sm:grid-cols-4">${kpi('Destinatarios', r.tot, 'tutores', 'indigo')}${kpi('Confirmaron', r.conf, c.requiereConf ? '' : 'no requiere', 'verde')}${kpi('Abrieron', r.ab, '', 'azul')}${kpi('Pendientes', pendientes.length, '', pendientes.length ? 'ambar' : 'gris')}</div>`
    + `<div class="grid gap-4 lg:grid-cols-[1fr_20rem]">`
    + tarjeta('Detalle por tutor y alumno', buscador('t-lect', 'Buscar tutor o alumno…') + tabla(['Tutor', 'Alumno(s)', 'Estado', 'Fecha'], filas, 'Sin destinatarios.', 't-lect'))
    + tarjeta('Contenido', `<div class="whitespace-pre-line text-sm text-slate-700">${esc(c.texto)}</div>${c.adjuntos.length ? `<div class="mt-3 flex flex-wrap gap-2">${c.adjuntos.map(a => `<span class="rounded-lg border border-slate-200 bg-slate-50 px-2 py-1 text-xs">📎 ${esc(a)}</span>`).join('')}</div>` : ''}`)
    + `</div><p class="mt-3 text-xs text-slate-500">"Reenviar a pendientes" es una propuesta de CU-32 que debe confirmarse.</p>`;
}
function reenviarPendientes(id) {
  const c = porId(S.comunicados, id);
  const pend = c.destinatarios.filter(d => !(c.requiereConf ? c.lecturas[d.tutorId]?.confirmado : c.lecturas[d.tutorId]?.abierto)).map(d => d.tutorId);
  publicar('ComunicadoPublicado', { comunicadoId: id, titulo: c.titulo, soloTutores: pend, reenvio: true });
  auditar('Reenvío a pendientes', c.titulo); guardar();
  toast(`Recordatorio enviado a ${pend.length} tutor(es).`, 'exito');
}
