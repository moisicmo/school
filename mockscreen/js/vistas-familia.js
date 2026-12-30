/* ============================================================
   App del padre de familia
   CU-26 Registrar el celular · CU-29 Consultar los avisos de cada hijo
   CU-31 Leer y confirmar un comunicado
   CU-34 Confirmar entrevista o pedir otra fecha · CU-35 Solicitar una reunión
   ============================================================ */

Object.assign(VISTAS, {
  inicioPadre: { titulo: 'Mis hijos', render: vInicioPadre },
  avisos: { titulo: 'Avisos', render: vAvisos },
  comunicadosPadre: { titulo: 'Comunicados', render: vComunicadosPadre },
  entrevistasPadre: { titulo: 'Entrevistas', render: vEntrevistasPadre },
});

function contextoPadre() {
  const u = usuarioActual(); const t = tutorDeUsuario(u.id);
  return { u, t, hijos: t ? hijosDeTutor(t.id) : [] };
}

function vInicioPadre() {
  const { u, t, hijos } = contextoPadre();
  if (!t) return alerta('Tu cuenta no está vinculada a ningún tutor.', 'error');
  const otros = S.dispositivos.filter(d => d.tutorId === t.id && d.id !== S.sesion.dispositivoId);
  const banner = S.sesion.dispositivoId
    ? `<div class="mb-4 flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 p-3 text-sm text-emerald-900">📱 Este dispositivo recibe los avisos push.${otros.length ? ` También: ${otros.map(d => esc(d.nombre)).join(', ')}.` : ''}</div>`
    : `<div class="mb-4 flex flex-wrap items-center justify-between gap-3 rounded-xl border border-indigo-200 bg-indigo-50 p-4">
        <div class="text-sm"><b>Este dispositivo no recibe avisos push.</b> ${otros.length ? `Los recibe en: ${otros.map(d => esc(d.nombre)).join(', ')}.` : 'Por ahora recibes los avisos solo por correo.'}</div>
        ${btn('📱 Activar avisos aquí', 'pedirPermisoPush()')}</div>`;
  const pendCom = S.comunicados.filter(c => c.estado === 'enviado' && c.requiereConf && c.destinatarios.some(d => d.tutorId === t.id) && !c.lecturas[t.id]?.confirmado).length;
  const pendEnt = S.entrevistas.filter(e => hijos.some(h => h.id === e.alumnoId) && e.estado === 'propuesta').length;
  const cards = hijos.map(h => {
    const av = S.avisos.filter(a => a.usuarioId === u.id && a.alumnoId === h.id);
    const ultima = av.filter(a => a.categoria === 'incidencia').sort((a, b) => (b.fecha + b.hora).localeCompare(a.fecha + a.hora))[0];
    const hoyN = av.filter(a => a.fecha === hoy() && a.categoria === 'incidencia').length;
    const nl = av.filter(a => !a.leido).length;
    return `<button onclick="ir('avisos',{alumnoId:'${h.id}'})" class="rounded-2xl border border-slate-200 bg-white p-5 text-left shadow-sm transition hover:border-indigo-300 hover:shadow">
      <div class="flex items-center gap-3"><div class="grid h-12 w-12 place-items-center rounded-full bg-gradient-to-br from-indigo-500 to-violet-500 font-semibold text-white">${iniciales(h.nombre)}</div>
        <div><div class="font-semibold">${esc(h.nombre)}</div><div class="text-sm text-slate-500">${esc(nombreParalelo(h.paraleloId))}</div></div></div>
      <div class="mt-4 flex flex-wrap gap-2">${hoyN ? badge(`${hoyN} aviso(s) hoy`, 'rojo') : badge('Sin incidencias hoy', 'verde')}${nl ? badge(`${nl} sin leer`, 'indigo') : ''}</div>
      ${ultima ? `<p class="mt-3 text-xs text-slate-500">Último aviso: ${esc(ultima.titulo)} · ${fmtFecha(ultima.fecha)}</p>` : ''}</button>`;
  }).join('');
  return encabezado(`Hola, ${esc(u.nombre.split(' ')[0])}`, 'Resumen de tus hijos. Como padre no ves el kardex: aquí tienes los avisos que ya te llegaron.', ['CU-26', 'CU-29'])
    + banner + `<div class="grid gap-4 sm:grid-cols-2">${cards}</div>`
    + `<div class="mt-6 grid gap-4 sm:grid-cols-2">${tarjetaAccesoRapido('📨', 'Comunicados', pendCom ? `${pendCom} por confirmar` : 'Todo al día', "ir('comunicadosPadre')")}${tarjetaAccesoRapido('🗓️', 'Entrevistas', pendEnt ? `${pendEnt} propuesta(s) por responder` : 'Sin pendientes', "ir('entrevistasPadre')")}</div>`;
}

/* ---------- CU-29 Avisos por hijo ---------- */
function vAvisos(p) {
  const { u, hijos } = contextoPadre();
  if (!hijos.length) return encabezado('Avisos', '', 'CU-29') + tarjeta('', vacio('🎒', 'No tienes hijos vinculados.'));
  const sel = hijos.some(h => h.id === p.alumnoId) ? p.alumnoId : hijos[0].id;
  const tabs = hijos.length > 1 ? `<div class="mb-5 flex gap-2 overflow-x-auto">${hijos.map(h => {
    const nl = S.avisos.filter(a => a.usuarioId === u.id && a.alumnoId === h.id && !a.leido).length;
    return `<button onclick="ir('avisos',{alumnoId:'${h.id}'})" class="whitespace-nowrap rounded-full px-4 py-1.5 text-sm font-medium ${h.id === sel ? 'bg-indigo-600 text-white' : 'border border-slate-200 bg-white text-slate-600 hover:bg-slate-50'}">${esc(h.nombre)}${nl ? ` · ${nl}` : ''}</button>`;
  }).join('')}</div>` : '';
  const lista = S.avisos.filter(a => a.usuarioId === u.id && a.alumnoId === sel).sort((a, b) => (b.fecha + b.hora).localeCompare(a.fecha + a.hora));
  const porFecha = {};
  lista.forEach(a => (porFecha[a.fecha] = porFecha[a.fecha] || []).push(a));
  const html = lista.length
    ? Object.entries(porFecha).map(([f, avs]) => `<div class="mb-5"><div class="mb-2 text-xs font-semibold uppercase tracking-wide text-slate-500">${f === hoy() ? 'Hoy' : fmtFechaLarga(f)}</div><div class="space-y-2">${avs.map(tarjetaAviso).join('')}</div></div>`).join('')
    : tarjeta('', vacio('🔕', 'No hay avisos de este hijo.'));
  // Se marcan como leídos después de mostrarlos
  setTimeout(() => { lista.forEach(a => { a.leido = true; }); guardar(); actualizarCampana(); }, 1200);
  return encabezado('Avisos', 'Los avisos que recibiste, separados por hijo, del más reciente al más antiguo.', 'CU-29') + tabs + html;
}

/* ---------- CU-31 Comunicados ---------- */
function vComunicadosPadre() {
  const { t } = contextoPadre();
  const cs = S.comunicados.filter(c => c.estado === 'enviado' && c.destinatarios.some(d => d.tutorId === t?.id)).sort((a, b) => (b.fecha + b.hora).localeCompare(a.fecha + a.hora));
  const items = cs.map(c => {
    const l = c.lecturas[t.id] || {};
    const est = l.confirmado ? badge('Confirmado', 'verde') : c.requiereConf ? badge('Por confirmar', 'ambar') : l.abierto ? badge('Leído', 'gris') : badge('Nuevo', 'indigo');
    return `<button onclick="leerComunicado('${c.id}')" class="flex w-full items-start gap-3 rounded-xl border border-slate-200 bg-white p-4 text-left shadow-sm hover:border-indigo-300">
      <div class="text-2xl">📨</div><div class="min-w-0 flex-1">
        <div class="flex flex-wrap items-center justify-between gap-2"><span class="font-semibold">${esc(c.titulo)}</span>${est}</div>
        <p class="line-clamp-2 text-sm text-slate-600">${esc(c.texto)}</p>
        <div class="mt-1 text-xs text-slate-400">${esc(nombreUsuario(c.emisorId))} · ${fmtFecha(c.fecha)} ${c.hora}${c.adjuntos.length ? ` · 📎 ${c.adjuntos.length}` : ''}</div></div></button>`;
  }).join('');
  return encabezado('Comunicados', 'Comunicados del colegio para ti. Algunos piden que confirmes la lectura.', 'CU-31')
    + (items ? `<div class="space-y-3">${items}</div>` : tarjeta('', vacio('📭', 'No tienes comunicados.')));
}
function leerComunicado(id) {
  const c = porId(S.comunicados, id); const t = tutorDeUsuario(S.sesion.usuarioId);
  const l = c.lecturas[t.id] = c.lecturas[t.id] || {};
  if (!l.abierto) { l.abierto = `${hoy()} ${horaActual()}`; guardar(); }
  const emisor = porId(S.usuarios, c.emisorId);
  modal(esc(c.titulo), `<div class="mb-2">${cu('CU-31')}</div>
    <div class="mb-3 text-xs text-slate-500">De ${esc(emisor?.nombre)} (${ROLES[emisor?.rol] || ''}) · ${fmtFecha(c.fecha)} ${c.hora}</div>
    <div class="whitespace-pre-line text-sm leading-relaxed text-slate-700">${esc(c.texto)}</div>
    ${c.adjuntos.length ? `<div class="mt-4 flex flex-wrap gap-2">${c.adjuntos.map(a => `<span class="rounded-lg border border-slate-200 bg-slate-50 px-3 py-1.5 text-xs">📎 ${esc(a)}</span>`).join('')}</div>` : ''}
    ${l.confirmado ? `<div class="mt-4">${alerta(`Confirmaste la lectura el ${fmtFechaHora(l.confirmado)}.`, 'exito')}</div>` : !c.requiereConf ? '<p class="mt-4 text-xs text-slate-400">Este comunicado no requiere confirmación: se registró que lo abriste.</p>' : ''}`,
    c.requiereConf && !l.confirmado
      ? btn('Cerrar', 'cerrarModal();render()', 'sec') + btn('✔ Confirmar lectura', `confirmarLectura('${c.id}')`, 'exito')
      : btn('Cerrar', 'cerrarModal();render()', 'sec'), 'max-w-xl');
}
function confirmarLectura(id) {
  const c = porId(S.comunicados, id); const t = tutorDeUsuario(S.sesion.usuarioId);
  c.lecturas[t.id].confirmado = `${hoy()} ${horaActual()}`;
  auditar('Confirmación de lectura', c.titulo); guardar(); cerrarModal(); render();
  toast('Lectura confirmada.', 'exito');
}

/* ---------- CU-34 / CU-35 Entrevistas ---------- */
function vEntrevistasPadre() {
  const { hijos } = contextoPadre(); const ids = hijos.map(h => h.id);
  const orden = { propuesta: 0, reprogramacion: 1, solicitada: 2, confirmada: 3, rechazada: 4 };
  const es = S.entrevistas.filter(e => ids.includes(e.alumnoId)).sort((a, b) => orden[a.estado] - orden[b.estado] || (a.fecha || '').localeCompare(b.fecha || ''));
  const acciones = e => e.estado === 'propuesta' ? btn('✔ Confirmar', `confirmarEntrevista('${e.id}')`, 'exito') + btn('Pedir otra fecha', `formOtraFecha('${e.id}')`, 'sec') : '';
  return encabezado('Entrevistas', 'Citas con los profesores de tus hijos.', ['CU-34', 'CU-35'], btn('+ Solicitar reunión', 'formSolicitud()'))
    + (es.length ? `<div class="grid gap-3 lg:grid-cols-2">${es.map(e => tarjetaEntrevista(e, acciones(e), 'padre')).join('')}</div>` : tarjeta('', vacio('🗓️', 'No tienes entrevistas.')));
}
function confirmarEntrevista(id) {
  const e = porId(S.entrevistas, id); const t = tutorDeUsuario(S.sesion.usuarioId);
  e.estado = 'confirmada'; e.nota = null; e.confirmadaPor = t.id;
  publicar('EntrevistaConfirmada', { entrevistaId: id, alumnoId: e.alumnoId, tutorId: t.id });
  auditar('Confirmación de entrevista', alumno(e.alumnoId).nombre); guardar(); render();
  toast('Entrevista confirmada. Se avisó al profesor.', 'exito');
}
function formOtraFecha(id) {
  modal('Pedir otra fecha', `<div class="mb-3">${cu('CU-34')}</div>
    <form id="f-otra" onsubmit="return guardarOtraFecha(event,'${id}')" class="space-y-3">
      <div class="grid grid-cols-2 gap-3">${campo('Fecha sugerida (opcional)', `<input name="fecha" type="date" min="${hoy()}" class="${INP}">`)}${campo('Hora (opcional)', `<input name="hora" type="time" class="${INP}">`)}</div>
      ${campo('Motivo', `<textarea name="motivo" required rows="2" placeholder="Ej.: ese día trabajo hasta las 18:00" class="${INP}"></textarea>`)}
    </form>`, btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Enviar pedido', 'f-otra'));
}
function guardarOtraFecha(ev, id) {
  const f = datosForm(ev); const e = porId(S.entrevistas, id); const t = tutorDeUsuario(S.sesion.usuarioId);
  e.estado = 'reprogramacion';
  e.nota = `${t.nombre} pide otra fecha${f.fecha ? `: sugiere el ${fmtFecha(f.fecha)}${f.hora ? ` a las ${f.hora}` : ''}` : ''}. Motivo: ${f.motivo.trim()}`;
  notificar([{ usuarioId: e.profesorId, alumnoId: e.alumnoId, categoria: 'entrevista', titulo: 'El tutor pide otra fecha', texto: e.nota, ref: e.id }],
    `<b>🗓️ Pedido de otra fecha</b><br>Aviso enviado a ${esc(nombreUsuario(e.profesorId))}.`);
  auditar('Pedido de otra fecha', alumno(e.alumnoId).nombre); guardar(); cerrarModal(); render();
  toast('Pedido enviado al profesor.', 'exito');
  return false;
}
function formSolicitud() {
  const { hijos } = contextoPadre();
  const opciones = hijos.map(h => {
    const asig = S.asignaciones.filter(a => a.paraleloId === h.paraleloId && !a.hasta);
    return `<optgroup label="${esc(h.nombre)}">${asig.map(a => `<option value="${h.id}|${a.profesorId}">${esc(nombreMateria(a.materiaId))} · ${esc(nombreUsuario(a.profesorId))}</option>`).join('')}</optgroup>`;
  }).join('');
  modal('Solicitar una reunión', `<div class="mb-3">${cu('CU-35')}</div>
    <form id="f-sol" onsubmit="return guardarSolicitud(event)" class="space-y-3">
      ${campo('Hijo y profesor', `<select name="destino" required class="${INP}">${opciones}</select>`)}
      ${campo('Motivo', `<textarea name="motivo" required rows="2" class="${INP}"></textarea>`)}
      ${campo('Días u horarios de preferencia (opcional)', `<input name="preferencias" placeholder="Ej.: martes o jueves por la tarde" class="${INP}">`)}
    </form>`, btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Enviar solicitud', 'f-sol'));
}
function guardarSolicitud(ev) {
  const f = datosForm(ev); const t = tutorDeUsuario(S.sesion.usuarioId);
  const [alumnoId, profesorId] = f.destino.split('|');
  const e = { id: nid('ent'), profesorId, alumnoId, tutorId: t.id, estado: 'solicitada', origen: 'tutor', fecha: null, hora: null, lugar: '', motivo: f.motivo.trim(), preferencias: f.preferencias.trim(), nota: null };
  S.entrevistas.push(e);
  // Evento propuesto en CU-35 (no estaba en el diseño original)
  publicar('ReunionSolicitada', { entrevistaId: e.id, alumnoId, texto: e.motivo });
  auditar('Solicitud de reunión', alumno(alumnoId).nombre); guardar(); cerrarModal(); render();
  toast('Solicitud enviada. El profesor te propondrá fecha y horario.', 'exito');
  return false;
}
