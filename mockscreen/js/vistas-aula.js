/* ============================================================
   App del profesor y del regente
   CU-18 Listas pendientes del día · CU-19 Registrar la asistencia
   CU-20 Corregir un registro · CU-21 Registrar una licencia
   CU-22 Registrar tarea no hecha · CU-23 Anular tarea no hecha
   CU-33 Programar entrevista · CU-36 Responder solicitud de reunión
   ============================================================ */

Object.assign(VISTAS, {
  listas: { titulo: 'Listas de hoy', render: vListas },
  lista: { titulo: 'Lista de asistencia', render: vLista, menu: 'listas' },
  licencias: { titulo: 'Licencias', render: vLicencias },
  tareas: { titulo: 'Tareas no hechas', render: vTareas },
  entrevistasProf: { titulo: 'Entrevistas', render: vEntrevistasProf },
});

const SEG = { P: 'emerald', F: 'rose', A: 'amber', L: 'sky' };
const claseSeg = k => `inline-block select-none rounded-lg border border-slate-200 px-2.5 py-1 text-xs font-medium text-slate-600 hover:bg-slate-50 peer-checked:border-${SEG[k]}-600 peer-checked:bg-${SEG[k]}-600 peer-checked:text-white`;

function opcionesAlumnos(paralelos) {
  return paralelos.map(p => `<optgroup label="${esc(nombreParalelo(p))}">${alumnosDeParalelo(p).map(a => `<option value="${a.id}">${esc(a.nombre)}</option>`).join('')}</optgroup>`).join('');
}

/* ---------- CU-18 Listas pendientes del día ---------- */
function vListas() {
  const u = usuarioActual(); const f = UI.fecha;
  const bloques = bloquesDelDia(f, u);
  const pend = S.pendientesEnvio.filter(x => x.autorId === u.id);
  const fechaSel = `<input type="date" value="${f}" onchange="UI.fecha=this.value||fechaBase();render()" class="${INP} w-auto" title="Fecha de las listas">`;
  const conex = `<label class="flex items-center gap-2 rounded-lg border border-slate-200 bg-white px-3 py-2 text-sm text-slate-600"><input type="checkbox" ${UI.sinConexion ? 'checked' : ''} onchange="UI.sinConexion=this.checked;render()" class="rounded"> Simular sin conexión</label>`;
  let cuerpo;
  if (!bloques.length) {
    cuerpo = tarjeta('', vacio('🎉', `<b class="text-slate-700">No hay listas pendientes.</b><br>${DIAS[diaSemana(f)]} sin clases${u.rol === 'profesor' ? ' para ti' : ''}.`));
  } else {
    const tomadas = bloques.filter(h => listaDe(f, h)).length;
    cuerpo = `<div class="mb-4 flex flex-wrap gap-2">${badge(`${bloques.length - tomadas} pendientes`, 'ambar')} ${badge(`${tomadas} tomadas`, 'verde')}</div>
      <div class="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">${bloques.map(h => tarjetaBloque(h, f, u)).join('')}</div>`;
  }
  const banner = pend.length ? alerta(`<div class="flex flex-wrap items-center justify-between gap-2"><span>📴 Tienes ${pend.length} lista(s) guardada(s) en el dispositivo, sin enviar.</span>${btn('Reconectar y enviar', 'reconectar()', 'sec', '!py-1')}</div>`, 'aviso', 'mb-4') : '';
  return encabezado('Listas de hoy', `${DIAS[diaSemana(f)]} ${fmtFechaCorta(f)} · ${u.rol === 'regente' ? 'todas las clases del colegio' : 'tus clases según el horario y tus asignaciones'}`, ['CU-18', 'CU-19', 'CU-20'], fechaSel + conex)
    + alerta('<b>Pendiente de definir:</b> si la asistencia la toma el profesor de cada materia, el regente o ambos. El prototipo permite ambos.', 'info', 'mb-4')
    + banner + cuerpo;
}
function tarjetaBloque(h, f, u) {
  const l = listaDe(f, h); const b = bloque(h.bloqueId);
  const sinEnviar = S.pendientesEnvio.some(x => x.fecha === f && x.horarioId === h.id);
  const marcas = l ? Object.values(l.marcas) : [];
  const resumen = l ? `<div class="mt-2 flex flex-wrap gap-1">${['F', 'A', 'L'].map(k => { const c = marcas.filter(x => x === k).length; return c ? badge(`${c} ${TIPOS[k].t.toLowerCase()}${c > 1 ? 's' : ''}`, TIPOS[k].c) : ''; }).join('') || badge('Todos presentes', 'verde')}</div>` : '';
  const abrir = `ir('lista',{fecha:'${f}',horarioId:'${h.id}'})`;
  return `<div class="rounded-xl border p-4 shadow-sm ${l ? 'border-emerald-200 bg-emerald-50/40' : 'border-slate-200 bg-white'}">
    <div class="flex items-start justify-between gap-2"><div>
      <div class="font-mono text-xs text-slate-500">${b.inicio} – ${b.fin}</div>
      <div class="font-semibold">${esc(nombreMateria(h.materiaId))}</div>
      <div class="text-sm text-slate-600">${esc(nombreParalelo(h.paraleloId))}</div>
      ${u.rol !== 'profesor' ? `<div class="text-xs text-slate-500">${esc(nombreUsuario(profesorDe(h.paraleloId, h.materiaId)))}</div>` : ''}</div>
      ${l ? badge('Tomada', 'verde') : sinEnviar ? badge('Sin enviar', 'ambar') : badge('Pendiente', 'gris')}</div>
    ${resumen}
    <div class="mt-3">${l ? btn('Ver o corregir', abrir, 'sec', 'w-full justify-center') : sinEnviar ? '' : btn('Pasar lista', abrir, 'pri', 'w-full justify-center')}</div></div>`;
}

/* ---------- CU-19 Registrar la asistencia · CU-20 Corregir ---------- */
function vLista(p) {
  const u = usuarioActual(); const h = porId(S.horario, p.horarioId); const f = p.fecha;
  const volver = btn('← Volver', "ir('listas')", 'sec');
  if (!h) return encabezado('Lista de asistencia', '', 'CU-19', volver) + alerta('La clase ya no existe en el horario.', 'error');
  if (u.rol === 'profesor' && profesorDe(h.paraleloId, h.materiaId) !== u.id) return encabezado('Lista de asistencia', '', 'CU-19', volver) + alerta('No tienes permiso sobre este paralelo y materia.', 'error');
  const l = listaDe(f, h); const b = bloque(h.bloqueId);
  const titulo = `${esc(nombreMateria(h.materiaId))} · ${esc(nombreParalelo(h.paraleloId))}`;
  const sub = `${DIAS[diaSemana(f)]} ${fmtFechaCorta(f)} · ${b.inicio}–${b.fin}`;
  if (l) return encabezado(titulo, `${sub} · tomada por ${esc(nombreUsuario(l.autorId))} a las ${l.hora}`, ['CU-19', 'CU-20'], volver) + vistaListaTomada(l, u);

  const als = alumnosDeParalelo(h.paraleloId);
  const filas = als.map((a, i) => {
    const lic = licenciaVigente(a.id, f); const def = lic ? 'L' : 'P';
    return `<div class="flex flex-wrap items-center justify-between gap-2 border-b border-slate-100 py-2.5 last:border-0">
      <div class="flex items-center gap-3"><span class="w-6 text-right text-xs text-slate-400">${i + 1}</span>
        <div><div class="font-medium">${esc(a.nombre)}</div>${lic ? `<div class="text-xs text-sky-700">🩺 Licencia vigente: ${esc(lic.motivo)}</div>` : ''}</div></div>
      <div class="flex gap-1">${['P', 'F', 'A', 'L'].map(k => `<label class="cursor-pointer"><input type="radio" name="m_${a.id}" value="${k}" ${k === def ? 'checked' : ''} ${lic ? 'data-lic="1"' : ''} class="peer sr-only"><span class="${claseSeg(k)}">${TIPOS[k].t}</span></label>`).join('')}</div></div>`;
  }).join('');
  return encabezado(titulo, sub, 'CU-19', volver)
    + (UI.sinConexion ? alerta('📴 Sin conexión: la lista se guardará en el dispositivo y se enviará al reconectar. <i>(Propuesta)</i>', 'aviso', 'mb-4') : '')
    + tarjeta(`Lista de ${als.length} alumnos`, `<p class="mb-3 text-xs text-slate-500">Todos empiezan como presentes; las licencias vigentes ya vienen marcadas (CU-21). Marca solo las faltas y los atrasos.</p>
        <form id="f-lista" onsubmit="return guardarLista(event,'${h.id}','${f}')">${filas || '<p class="text-sm text-slate-500">El paralelo no tiene alumnos activos.</p>'}</form>`,
      btn('Todos presentes', 'todosPresentes()', 'fant', '!py-1'))
    + `<div class="sticky bottom-4 mt-4 flex justify-end">${btnSubmit('Guardar lista', 'f-lista', 'pri', 'shadow-lg !px-6 !py-3')}</div>`;
}
function todosPresentes() {
  document.querySelectorAll('#f-lista input[value="P"]').forEach(r => {
    const lic = document.querySelector(`#f-lista input[name="${r.name}"][data-lic]`);
    if (!lic) r.checked = true;
  });
}
function guardarLista(e, hid, f) {
  e.preventDefault();
  const h = porId(S.horario, hid); const u = usuarioActual();
  if (listaDe(f, h)) { toast('La lista de este bloque ya fue tomada. Usa la corrección (CU-20).', 'error'); ir('lista', { fecha: f, horarioId: hid }); return false; }
  const fd = new FormData(e.target); const marcas = {};
  alumnosDeParalelo(h.paraleloId).forEach(a => { marcas[a.id] = fd.get('m_' + a.id) || 'P'; });
  const datos = { fecha: f, horarioId: hid, paraleloId: h.paraleloId, bloqueId: h.bloqueId, materiaId: h.materiaId, autorId: u.id, hora: horaActual(), marcas };
  if (UI.sinConexion) {
    S.pendientesEnvio.push(datos); guardar();
    toast('📴 Sin conexión: la lista quedó guardada en el dispositivo.', 'info');
    ir('listas'); return false;
  }
  registrarLista(datos); ir('listas');
  return false;
}
function registrarLista(d) {
  const l = { id: nid('l'), ...d };
  S.listas.push(l);
  let n = 0;
  Object.entries(l.marcas).forEach(([aid, m]) => {
    if (m !== 'F' && m !== 'A') return;
    n++;
    publicar(m === 'F' ? 'FaltaRegistrada' : 'AtrasoRegistrado', { alumnoId: aid, materiaId: l.materiaId, fecha: l.fecha, hora: horaActual(), bloque: etiquetaBloque(l.bloqueId), ref: `${l.id}:${aid}`, listaId: l.id });
  });
  auditar('Registro de asistencia', `${nombreMateria(l.materiaId)} · ${nombreParalelo(l.paraleloId)} · ${l.fecha}`); guardar();
  toast(`Lista guardada. ${n ? `${n} incidencia(s): se avisa a los tutores.` : 'Todos presentes.'}`, 'exito');
}
function reconectar() {
  const u = usuarioActual();
  const mias = S.pendientesEnvio.filter(x => x.autorId === u.id);
  S.pendientesEnvio = S.pendientesEnvio.filter(x => x.autorId !== u.id);
  UI.sinConexion = false;
  mias.forEach(d => {
    const h = porId(S.horario, d.horarioId);
    if (h && listaDe(d.fecha, h)) toast(`La lista de ${esc(nombreMateria(d.materiaId))} ya había sido tomada por otra persona: se descartó la copia local.`, 'error');
    else registrarLista(d);
  });
  guardar(); render();
}
function vistaListaTomada(l, u) {
  const fueraPlazo = u.rol === 'profesor' && l.fecha !== hoy();
  const filas = Object.keys(l.marcas).map(alumno).filter(Boolean).sort((a, b) => a.nombre.localeCompare(b.nombre)).map(a => {
    const cs = S.correcciones.filter(c => c.listaId === l.id && c.alumnoId === a.id);
    return [esc(a.nombre), badgeTipo(l.marcas[a.id]),
      cs.map(c => `<div class="text-xs text-slate-500"><span class="line-through">${TIPOS[c.de].t}</span> → ${TIPOS[c.a].t} · ${esc(c.motivo)} <span class="text-slate-400">(${esc(nombreUsuario(c.autorId))}, ${fmtFechaCorta(c.fecha)} ${c.hora})</span></div>`).join(''),
      btn('Corregir', `formCorreccion('${l.id}','${a.id}')`, 'fant', '!px-2 !py-1')];
  });
  return (fueraPlazo ? alerta('<i>Propuesta:</i> pasado el día de la clase, solo el regente puede corregir esta lista.', 'aviso', 'mb-4') : '')
    + tarjeta('Registros', tabla(['Alumno', 'Marca', 'Correcciones', ''], filas))
    + `<p class="mt-3 text-xs text-slate-500">El registro original no se borra: cada corrección queda anotada con quién y cuándo, y se refleja en el kardex.</p>`;
}
function formCorreccion(lid, aid) {
  const l = porId(S.listas, lid); const u = usuarioActual();
  if (u.rol === 'profesor' && l.fecha !== hoy()) {
    return modal('Fuera de plazo', alerta('El plazo para que el profesor corrija terminó (el mismo día de la clase). Pide la corrección al regente.', 'error') + `<p class="mt-3 text-xs text-slate-500">Regla propuesta en CU-20; debe confirmarse.</p>`, btn('Entendido', 'cerrarModal()'));
  }
  const actual = l.marcas[aid];
  modal(`Corregir · ${esc(alumno(aid).nombre)}`, `<div class="mb-3">${cu('CU-20')}</div>
    <form id="f-cor" onsubmit="return guardarCorreccion(event,'${lid}','${aid}')" class="space-y-3">
      <p class="text-sm">Marca actual: ${badgeTipo(actual)}</p>
      ${campo('Nueva marca', `<select name="nueva" class="${INP}">${['P', 'F', 'A', 'L'].filter(k => k !== actual).map(k => `<option value="${k}">${TIPOS[k].t}</option>`).join('')}</select>`)}
      ${campo('Motivo', `<input name="motivo" required placeholder="Ej.: llegó con justificación" class="${INP}">`)}
      <p class="text-xs text-slate-500">El original no se borra: la corrección queda en el kardex y se avisa a los tutores (CU-28).</p></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Guardar corrección', 'f-cor'));
}
function guardarCorreccion(e, lid, aid) {
  const f = datosForm(e);
  aplicarCorreccion(lid, aid, f.nueva, f.motivo.trim());
  cerrarModal(); render(); toast('Corrección guardada.', 'exito');
  return false;
}
function aplicarCorreccion(lid, aid, nueva, motivo) {
  const l = porId(S.listas, lid); const de = l.marcas[aid];
  if (de === nueva) return;
  S.correcciones.push({ id: nid('co'), listaId: lid, alumnoId: aid, de, a: nueva, motivo, autorId: S.sesion.usuarioId, fecha: hoy(), hora: horaActual() });
  l.marcas[aid] = nueva;
  publicar('AsistenciaCorregida', { alumnoId: aid, materiaId: l.materiaId, fecha: l.fecha, de, a: nueva, motivo, ref: `${lid}:${aid}`, listaId: lid, bloque: etiquetaBloque(l.bloqueId) });
  auditar('Corrección de asistencia', `${alumno(aid).nombre}: ${TIPOS[de].t} → ${TIPOS[nueva].t}`);
  guardar();
}

/* ---------- CU-21 Licencias ---------- */
function vLicencias() {
  const f = hoy();
  const filas = S.licencias.slice().sort((a, b) => b.desde.localeCompare(a.desde)).map(l => {
    const a = alumno(l.alumnoId);
    const est = f < l.desde ? badge('Próxima', 'azul') : f > l.hasta ? badge('Concluida', 'gris') : badge('Vigente', 'verde');
    return [`<div class="font-medium">${esc(a?.nombre)}</div><div class="text-xs text-slate-500">${esc(nombreParalelo(a?.paraleloId))}</div>`,
      `${fmtFechaCorta(l.desde)} – ${fmtFechaCorta(l.hasta)}`, esc(l.motivo), l.respaldo ? `📎 ${esc(l.respaldo)}` : '—', est,
      `<span class="text-xs text-slate-500">${esc(nombreUsuario(l.autorId))}</span>`];
  });
  return encabezado('Licencias', 'Permisos para faltar. Las listas muestran al alumno con licencia y no se envía aviso de falta.', 'CU-21', btn('+ Registrar licencia', 'formLicencia()'))
    + tarjeta('', tabla(['Alumno', 'Fechas', 'Motivo', 'Respaldo', 'Estado', 'Registró'], filas, 'No hay licencias registradas.'));
}
function formLicencia() {
  modal('Registrar licencia', `<div class="mb-3">${cu('CU-21')}</div>
    <form id="f-lic" onsubmit="return guardarLicencia(event)" class="space-y-3">
      ${campo('Alumno', `<select name="alumnoId" required class="${INP}">${opcionesAlumnos(S.paralelos.map(p => p.id))}</select>`)}
      <div class="grid grid-cols-2 gap-3">${campo('Desde', `<input name="desde" type="date" required value="${hoy()}" class="${INP}">`)}${campo('Hasta', `<input name="hasta" type="date" required value="${hoy()}" class="${INP}">`)}</div>
      ${campo('Motivo', `<input name="motivo" required placeholder="Ej.: viaje familiar, cita médica" class="${INP}">`)}
      ${campo('Respaldo (opcional)', `<input name="respaldo" type="file" class="block w-full text-sm file:mr-3 file:rounded-lg file:border-0 file:bg-indigo-50 file:px-3 file:py-2 file:text-indigo-700">`)}
      <div id="lic-error"></div></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Guardar licencia', 'f-lic'));
}
function guardarLicencia(e) {
  e.preventDefault();
  const fd = new FormData(e.target);
  const desde = fd.get('desde'), hasta = fd.get('hasta');
  if (hasta < desde) return errorEn('lic-error', 'La fecha "hasta" no puede ser anterior a "desde".');
  const lic = { id: nid('li'), alumnoId: fd.get('alumnoId'), desde, hasta, motivo: String(fd.get('motivo')).trim(), respaldo: fd.get('respaldo')?.name || '', autorId: S.sesion.usuarioId, fecha: hoy() };
  S.licencias.push(lic);
  auditar('Registro de licencia', alumno(lic.alumnoId).nombre); guardar();
  const faltas = S.listas.filter(l => l.fecha >= desde && l.fecha <= hasta && l.marcas[lic.alumnoId] === 'F');
  if (faltas.length) {
    modal('Faltas registradas en esas fechas', alerta(`Licencia guardada. ${esc(alumno(lic.alumnoId).nombre)} ya tiene ${faltas.length} falta(s) registrada(s) en esas fechas:`, 'aviso')
      + `<ul class="mt-3 space-y-1 text-sm">${faltas.map(l => `<li>• ${fmtFecha(l.fecha)} · ${etiquetaBloque(l.bloqueId)} · ${esc(nombreMateria(l.materiaId))}</li>`).join('')}</ul>
      <p class="mt-3 text-sm">¿Convertirlas en licencia? Se registrará como corrección (CU-20) y se avisará a los tutores.</p>`,
      btn('No, dejarlas', 'cerrarModal();render()', 'sec') + btn('Convertir en licencia', `convertirFaltas('${lic.id}')`));
  } else {
    cerrarModal(); render(); toast('Licencia guardada. Las listas de esos días mostrarán al alumno con licencia.', 'exito');
  }
  return false;
}
function convertirFaltas(lid) {
  const lic = porId(S.licencias, lid);
  const faltas = S.listas.filter(l => l.fecha >= lic.desde && l.fecha <= lic.hasta && l.marcas[lic.alumnoId] === 'F');
  faltas.forEach(l => aplicarCorreccion(l.id, lic.alumnoId, 'L', `Licencia: ${lic.motivo}`));
  cerrarModal(); render(); toast(`${faltas.length} falta(s) convertida(s) en licencia.`, 'exito');
}

/* ---------- CU-22 / CU-23 Tareas no hechas ---------- */
function vTareas(p) {
  const u = usuarioActual();
  const asig = S.asignaciones.filter(a => a.profesorId === u.id && !a.hasta);
  const sel = porId(asig, p.asig) ? p.asig : asig[0]?.id;
  const a = porId(S.asignaciones, sel);
  const als = a ? alumnosDeParalelo(a.paraleloId) : [];
  const form = asig.length ? `<form id="f-tarea" onsubmit="return guardarTareas(event)" class="space-y-3">
      <div class="grid gap-3 sm:grid-cols-2">
        ${campo('Curso y materia', `<select name="asig" onchange="ir('tareas',{asig:this.value})" class="${INP}">${asig.map(x => `<option value="${x.id}" ${x.id === sel ? 'selected' : ''}>${esc(nombreParalelo(x.paraleloId))} · ${esc(nombreMateria(x.materiaId))}</option>`).join('')}</select>`)}
        ${campo('Fecha', `<input name="fecha" type="date" required value="${hoy()}" max="${hoy()}" class="${INP}">`)}
      </div>
      ${campo('Tarea', `<input name="descripcion" required placeholder="Ej.: Ejercicios 1 al 10 de la página 45" class="${INP}">`)}
      <div><div class="mb-1 text-sm font-medium text-slate-700">Alumnos que no la entregaron</div>
        <div class="grid gap-1 sm:grid-cols-2 lg:grid-cols-3">${als.map(x => `<label class="flex cursor-pointer items-center gap-2 rounded-lg border border-slate-200 px-3 py-2 text-sm hover:bg-slate-50 has-[:checked]:border-violet-400 has-[:checked]:bg-violet-50"><input type="checkbox" name="alumnos" value="${x.id}" class="rounded"> ${esc(x.nombre)}</label>`).join('')}</div></div>
      <div id="tarea-error"></div>${btnSubmit('Registrar tarea no hecha', 'f-tarea')}</form>`
    : alerta('No tienes cursos asignados (CU-10).', 'aviso');
  const mias = S.tareas.filter(t => t.profesorId === u.id).sort((x, y) => y.fecha.localeCompare(x.fecha));
  const filas = mias.map(t => [fmtFechaCorta(t.fecha), esc(alumno(t.alumnoId)?.nombre), esc(nombreParalelo(t.paraleloId)), esc(nombreMateria(t.materiaId)), esc(t.descripcion),
    t.anulado ? `${badge('Anulada', 'gris')}<div class="text-xs text-slate-500">${esc(t.anulado.motivo)}</div>` : badge('Registrada', 'violeta'),
    t.anulado ? '' : btn('Anular', `formAnularTarea('${t.id}')`, 'fant', '!px-2 !py-1 !text-rose-600')]);
  return encabezado('Tareas no hechas', 'Registra a los alumnos que no presentaron una tarea de tu materia. Se avisa a sus tutores al instante.', ['CU-22', 'CU-23'])
    + tarjeta('Nuevo registro', form, '', 'mb-4')
    + tarjeta('Mis registros', tabla(['Fecha', 'Alumno', 'Curso', 'Materia', 'Tarea', 'Estado', ''], filas, 'Aún no registraste tareas no hechas.'));
}
function guardarTareas(e) {
  e.preventDefault();
  const fd = new FormData(e.target); const u = usuarioActual();
  const a = porId(S.asignaciones, fd.get('asig'));
  if (!a || a.profesorId !== u.id || a.hasta) return errorEn('tarea-error', 'No tienes asignado ese curso y materia.');
  const ids = fd.getAll('alumnos');
  if (!ids.length) return errorEn('tarea-error', 'Marca al menos un alumno.');
  const fecha = fd.get('fecha'); const descripcion = String(fd.get('descripcion')).trim();
  ids.forEach(aid => {
    const t = { id: nid('tn'), fecha, alumnoId: aid, paraleloId: a.paraleloId, materiaId: a.materiaId, profesorId: u.id, descripcion, anulado: null };
    S.tareas.push(t);
    publicar('TareaNoHechaRegistrada', { alumnoId: aid, materiaId: a.materiaId, fecha, hora: horaActual(), ref: t.id, tareaId: t.id, detalle: descripcion });
  });
  auditar('Registro de tarea no hecha', `${descripcion} (${ids.length} alumnos)`); guardar(); render();
  toast(`Tarea no hecha registrada para ${ids.length} alumno(s).`, 'exito');
  return false;
}
function formAnularTarea(id) {
  const t = porId(S.tareas, id);
  modal('Anular tarea no hecha', `<div class="mb-3">${cu('CU-23')}</div>
    <p class="mb-3 text-sm"><b>${esc(alumno(t.alumnoId)?.nombre)}</b> · ${esc(nombreMateria(t.materiaId))} · ${fmtFechaCorta(t.fecha)}<br><span class="text-slate-500">${esc(t.descripcion)}</span></p>
    <form id="f-anu" onsubmit="return guardarAnulacion(event,'${id}')">${campo('Motivo', `<input name="motivo" required placeholder="Ej.: la tarea sí fue entregada" class="${INP}">`)}</form>
    <p class="mt-3 text-xs text-slate-500">El registro no se borra: queda como anulado en el kardex y se avisa a los tutores.</p>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Anular', 'f-anu', 'peligro'));
}
function guardarAnulacion(e, id) {
  const f = datosForm(e); const t = porId(S.tareas, id); const u = usuarioActual();
  if (t.profesorId !== u.id) { cerrarModal(); toast('Sin permiso: solo quien registró la tarea puede anularla.', 'error'); return false; }
  t.anulado = { motivo: f.motivo.trim(), autorId: u.id, fecha: hoy(), hora: horaActual() };
  // Evento propuesto en CU-23 (no estaba en el diseño original)
  publicar('TareaNoHechaAnulada', { alumnoId: t.alumnoId, materiaId: t.materiaId, fecha: t.fecha, de: 'T', anulacion: true, motivo: t.anulado.motivo, ref: t.id, tareaId: t.id });
  auditar('Anulación de tarea no hecha', alumno(t.alumnoId).nombre); guardar(); cerrarModal(); render();
  toast('Registro anulado.', 'exito');
  return false;
}

/* ---------- CU-33 / CU-36 Entrevistas del profesor ---------- */
const ESTADOS_ENT = {
  solicitada: ['Solicitud pendiente', 'ambar'], propuesta: ['Esperando al tutor', 'azul'], reprogramacion: ['Pide otra fecha', 'ambar'],
  confirmada: ['Confirmada', 'verde'], rechazada: ['Rechazada', 'gris'],
};
function tarjetaEntrevista(e, acciones, vista) {
  const a = alumno(e.alumnoId); const [et, col] = ESTADOS_ENT[e.estado];
  const quien = vista === 'profesor'
    ? `Tutores de <b>${esc(a?.nombre)}</b> · ${esc(nombreParalelo(a?.paraleloId))}${e.tutorId ? ` · solicitó ${esc(porId(S.tutores, e.tutorId)?.nombre)}` : ''}`
    : `<b>${esc(nombreUsuario(e.profesorId))}</b> · por ${esc(a?.nombre)}`;
  return `<div class="rounded-xl border border-slate-200 bg-white p-4">
    <div class="flex flex-wrap items-start justify-between gap-2"><div class="text-sm">${quien}</div>${badge(et, col)}</div>
    ${e.fecha ? `<div class="mt-2 text-lg font-semibold">📅 ${fmtFecha(e.fecha)} · ${e.hora}</div><div class="text-sm text-slate-600">📍 ${esc(e.lugar)}</div>` : ''}
    <p class="mt-2 text-sm text-slate-700"><span class="text-slate-500">Motivo:</span> ${esc(e.motivo)}</p>
    ${e.preferencias ? `<p class="text-sm text-slate-700"><span class="text-slate-500">Preferencia del tutor:</span> ${esc(e.preferencias)}</p>` : ''}
    ${e.nota ? `<p class="mt-2 rounded-lg bg-amber-50 p-2 text-sm text-amber-900">${esc(e.nota)}</p>` : ''}
    ${acciones ? `<div class="mt-3 flex flex-wrap gap-2">${acciones}</div>` : ''}</div>`;
}
function vEntrevistasProf() {
  const u = usuarioActual(); const mias = S.entrevistas.filter(e => e.profesorId === u.id);
  const grupo = (titulo, estados, acciones) => {
    const es = mias.filter(e => estados.includes(e.estado)).sort((a, b) => (a.fecha || '').localeCompare(b.fecha || ''));
    return es.length ? tarjeta(`${titulo} ${badge(es.length)}`, `<div class="grid gap-3 lg:grid-cols-2">${es.map(e => tarjetaEntrevista(e, acciones(e), 'profesor')).join('')}</div>`, '', 'mb-4') : '';
  };
  return encabezado('Entrevistas', 'Cita a los tutores de tus alumnos y responde sus solicitudes de reunión.', ['CU-33', 'CU-36'], btn('+ Programar entrevista', 'formEntrevista()'))
    + grupo('Solicitudes de los tutores', ['solicitada'], e => btn('Proponer fecha', `formEntrevista('${e.id}')`) + btn('Rechazar', `formRechazo('${e.id}')`, 'sec'))
    + grupo('El tutor pidió otra fecha', ['reprogramacion'], e => btn('Proponer nueva fecha', `formEntrevista('${e.id}')`))
    + grupo('Esperando respuesta del tutor', ['propuesta'], () => '')
    + grupo('Confirmadas', ['confirmada'], () => '')
    + grupo('Rechazadas', ['rechazada'], () => '')
    + (mias.length ? '' : tarjeta('', vacio('🗓️', 'No tienes entrevistas.')));
}
function formEntrevista(id) {
  const u = usuarioActual(); const e = id ? porId(S.entrevistas, id) : null;
  const alumnoCampo = e
    ? `<p class="text-sm">Alumno: <b>${esc(alumno(e.alumnoId)?.nombre)}</b> · ${esc(nombreParalelo(alumno(e.alumnoId)?.paraleloId))}</p>${e.preferencias ? `<p class="text-sm text-slate-600">Preferencia del tutor: ${esc(e.preferencias)}</p>` : ''}${e.nota ? `<p class="rounded-lg bg-amber-50 p-2 text-sm text-amber-900">${esc(e.nota)}</p>` : ''}`
    : campo('Alumno', `<select name="alumnoId" required class="${INP}">${opcionesAlumnos(paralelosDeProfesor(u.id))}</select>`, 'Solo alumnos de tus cursos.');
  modal(e ? (e.estado === 'solicitada' ? 'Responder solicitud' : 'Proponer nueva fecha') : 'Programar entrevista', `<div class="mb-3">${cu(e?.estado === 'solicitada' ? 'CU-36' : 'CU-33')}</div>
    <form id="f-ent" onsubmit="return guardarEntrevista(event,'${id || ''}')" class="space-y-3">
      ${alumnoCampo}
      <div class="grid grid-cols-2 gap-3">${campo('Fecha', `<input name="fecha" type="date" required min="${hoy()}" value="${sumarDiasHabiles(hoy(), 2)}" class="${INP}">`)}${campo('Hora', `<input name="hora" type="time" required value="15:00" class="${INP}">`)}</div>
      ${campo('Lugar', `<input name="lugar" required value="${esc(e?.lugar || 'Sala de profesores')}" class="${INP}">`)}
      ${campo('Motivo', `<textarea name="motivo" required rows="2" class="${INP}">${esc(e?.motivo || '')}</textarea>`)}
    </form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Enviar propuesta', 'f-ent'));
}
function guardarEntrevista(ev, id) {
  const f = datosForm(ev); const u = usuarioActual();
  let e;
  if (id) {
    e = porId(S.entrevistas, id);
    Object.assign(e, { fecha: f.fecha, hora: f.hora, lugar: f.lugar.trim(), motivo: f.motivo.trim(), estado: 'propuesta', nota: null });
  } else {
    const a = alumno(f.alumnoId);
    if (!paralelosDeProfesor(u.id).includes(a.paraleloId)) { toast('El alumno no pertenece a tus cursos.', 'error'); return false; }
    e = { id: nid('ent'), profesorId: u.id, alumnoId: a.id, tutorId: null, estado: 'propuesta', origen: 'profesor', fecha: f.fecha, hora: f.hora, lugar: f.lugar.trim(), motivo: f.motivo.trim(), preferencias: '', nota: null };
    S.entrevistas.push(e);
  }
  publicar('EntrevistaPropuesta', { entrevistaId: e.id, alumnoId: e.alumnoId, texto: `${fmtFecha(e.fecha)} ${e.hora}` });
  auditar('Propuesta de entrevista', alumno(e.alumnoId).nombre); guardar(); cerrarModal(); render();
  toast('Entrevista propuesta. Esperando la respuesta del tutor.', 'exito');
  return false;
}
function formRechazo(id) {
  modal('Rechazar solicitud', `<div class="mb-3">${cu('CU-36')}</div><form id="f-rech" onsubmit="return guardarRechazo(event,'${id}')">${campo('Motivo del rechazo', `<textarea name="motivo" required rows="2" class="${INP}"></textarea>`)}</form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Rechazar', 'f-rech', 'peligro'));
}
function guardarRechazo(ev, id) {
  const f = datosForm(ev); const e = porId(S.entrevistas, id);
  e.estado = 'rechazada'; e.nota = `Motivo del rechazo: ${f.motivo.trim()}`;
  const t = porId(S.tutores, e.tutorId);
  if (t) notificar([{ usuarioId: t.usuarioId, alumnoId: e.alumnoId, categoria: 'entrevista', titulo: 'Solicitud de reunión rechazada', texto: `${nombreUsuario(e.profesorId)} no puede atender la reunión. ${e.nota}`, ref: e.id, canales: canalesTutor(t) }],
    `<b>🗓️ Solicitud rechazada</b><br>Aviso enviado a ${esc(t.nombre)}.`);
  auditar('Rechazo de solicitud de reunión', alumno(e.alumnoId).nombre); guardar(); cerrarModal(); render();
  toast('Solicitud rechazada.', 'exito');
  return false;
}
