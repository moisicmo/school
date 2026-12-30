/* ============================================================
   Panel de la dirección
   CU-24 Consultar el kardex · CU-25 Imprimir o exportar a PDF
   CU-38 Vista general del colegio (solo lectura)
   ============================================================ */

Object.assign(VISTAS, {
  vistaGeneral: { titulo: 'Vista general', render: vVistaGeneral },
  cursoDetalle: { titulo: 'Detalle del curso', render: vCursoDetalle, menu: 'vistaGeneral' },
  kardex: { titulo: 'Kardex', render: vKardex },
});

/* ---------- CU-38 Vista general ---------- */
function vVistaGeneral() {
  const f = UI.fecha; const per = periodoDe(f);
  const ini = per?.inicio || gestionVigente()?.inicio || '0000-00-00';
  const bl = bloquesDelDia(f, null); const tomadas = bl.filter(h => listaDe(f, h)).length;
  const marcasHoy = S.listas.filter(l => l.fecha === f).flatMap(l => Object.values(l.marcas));
  const listasPer = S.listas.filter(l => l.fecha >= ini && l.fecha <= f);
  const tareasPer = S.tareas.filter(t => !t.anulado && t.fecha >= ini && t.fecha <= f);
  const coms = S.comunicados.filter(c => c.estado === 'enviado');
  const pctLect = coms.length ? Math.round(coms.reduce((s, c) => s + lecturaComunicado(c).pct, 0) / coms.length) : 0;
  const ents = S.entrevistas.filter(e => ['propuesta', 'confirmada'].includes(e.estado) && e.fecha >= hoy()).sort((a, b) => (a.fecha + a.hora).localeCompare(b.fecha + b.hora));

  const kpis = `<div class="mb-4 grid gap-3 sm:grid-cols-3 lg:grid-cols-6">
    ${kpi('Listas tomadas', `${tomadas}/${bl.length}`, 'del día', 'indigo')}
    ${kpi('Faltas', marcasHoy.filter(m => m === 'F').length, 'del día', 'rojo')}
    ${kpi('Atrasos', marcasHoy.filter(m => m === 'A').length, 'del día', 'ambar')}
    ${kpi('Tareas no hechas', tareasPer.length, per ? per.nombre.toLowerCase() : 'gestión', 'violeta')}
    ${kpi('Lectura', `${pctLect}%`, `${coms.length} comunicado(s)`, 'verde')}
    ${kpi('Entrevistas', ents.length, 'programadas', 'azul')}</div>`;

  const filasCursos = S.paralelos.map(p => {
    const ms = listasPer.filter(l => l.paraleloId === p.id).flatMap(l => Object.values(l.marcas));
    const pres = ms.filter(m => m === 'P' || m === 'L').length;
    return [`<b>${esc(nombreParalelo(p.id))}</b>`, alumnosDeParalelo(p.id).length, ms.length ? barra(Math.round(pres * 100 / ms.length)) : '—',
      ms.filter(m => m === 'F').length, ms.filter(m => m === 'A').length, tareasPer.filter(t => t.paraleloId === p.id).length,
      btn('Ver curso', `ir('cursoDetalle',{paraleloId:'${p.id}'})`, 'fant', '!px-2 !py-1')];
  });
  const filasComs = coms.slice().sort((a, b) => (b.fecha + b.hora).localeCompare(a.fecha + a.hora)).slice(0, 5).map(c => [
    `<button onclick="ir('comunicadoDetalle',{id:'${c.id}'})" class="text-left font-medium text-indigo-700 hover:underline">${esc(c.titulo)}</button><div class="text-xs text-slate-500">${esc(nombreUsuario(c.emisorId))} · ${fmtFecha(c.fecha)}</div>`,
    barra(lecturaComunicado(c).pct)]);
  const listaEnts = ents.slice(0, 6).map(e => `<div class="flex items-start justify-between gap-2 border-b border-slate-100 py-2 text-sm last:border-0">
      <div><div class="font-medium">${fmtFecha(e.fecha)} · ${e.hora}</div><div class="text-xs text-slate-500">${esc(nombreUsuario(e.profesorId))} con tutores de ${esc(alumno(e.alumnoId)?.nombre)}</div></div>
      ${badge(ESTADOS_ENT[e.estado][0], ESTADOS_ENT[e.estado][1])}</div>`).join('');
  const fechaSel = `<input type="date" value="${f}" onchange="UI.fecha=this.value||fechaBase();render()" class="${INP} w-auto">`;

  return encabezado('Vista general del colegio', `${fmtFechaLarga(f)}${per ? ` · ${per.nombre}` : ''}`, 'CU-38', fechaSel)
    + alerta('👁️ Vista de solo lectura: ninguna pantalla de esta sección permite modificar datos.', 'info', 'mb-4')
    + kpis
    + tarjeta(`Asistencia por curso <span class="text-xs font-normal text-slate-500">(${per ? per.nombre.toLowerCase() : 'gestión'} hasta la fecha)</span>`,
      tabla(['Curso', 'Alumnos', 'Asistencia', 'Faltas', 'Atrasos', 'Tareas no hechas', ''], filasCursos), '', 'mb-4')
    + `<div class="grid gap-4 lg:grid-cols-2">`
    + tarjeta('Comunicados recientes', tabla(['Comunicado', 'Lectura'], filasComs, 'No hay comunicados enviados.'))
    + tarjeta('Próximas entrevistas', listaEnts || '<p class="py-6 text-center text-sm text-slate-500">No hay entrevistas programadas.</p>')
    + `</div>`;
}
function vCursoDetalle(p) {
  const pid = p.paraleloId; const per = periodoDe(UI.fecha); const ini = per?.inicio || '0000-00-00';
  const volver = btn('← Vista general', "ir('vistaGeneral')", 'sec');
  if (!porId(S.paralelos, pid)) return encabezado('Curso', '', 'CU-38', volver) + alerta('El curso no existe.', 'error');
  const filas = alumnosDeParalelo(pid).map(a => {
    const t = totalesKardex(kardexAlumno(a.id).filter(i => i.fecha >= ini));
    const n = (v, c) => v ? `<span class="font-semibold ${c}">${v}</span>` : '<span class="text-slate-300">0</span>';
    return [`<b>${esc(a.nombre)}</b><div class="text-xs text-slate-500">${esc(a.codigo)}</div>`, n(t.F, 'text-rose-700'), n(t.A, 'text-amber-700'), n(t.L, 'text-sky-700'), n(t.T, 'text-violet-700'),
      btn('Ver kardex', `ir('kardex',{alumnoId:'${a.id}'})`, 'fant', '!px-2 !py-1')];
  });
  return encabezado(esc(nombreParalelo(pid)), `Incidencias ${per ? `del ${per.nombre.toLowerCase()}` : 'de la gestión'} · solo lectura`, 'CU-38', volver)
    + tarjeta('', tabla(['Alumno', 'Faltas', 'Atrasos', 'Licencias', 'Tareas no hechas', ''], filas, 'Sin alumnos activos.'));
}

/* ---------- CU-24 Kardex ---------- */
function vKardex(p) {
  const u = usuarioActual();
  if (u.rol !== 'direccion') return alerta('Solo la dirección puede ver el kardex.', 'error');
  const aid = alumno(p.alumnoId) ? p.alumnoId : null;
  const lista = S.alumnos.slice().sort((a, b) => a.nombre.localeCompare(b.nombre)).map(a => `<button data-filtro="${esc((a.nombre + ' ' + a.codigo + ' ' + nombreParalelo(a.paraleloId)).toLowerCase())}" onclick="ir('kardex',{alumnoId:'${a.id}'})" class="block w-full rounded-lg px-3 py-2 text-left text-sm ${a.id === aid ? 'bg-indigo-50 text-indigo-800' : 'hover:bg-slate-50'}">
      <div class="font-medium">${esc(a.nombre)}${a.activo ? '' : ' <span class="text-xs text-slate-400">(baja)</span>'}</div><div class="text-xs text-slate-500">${esc(a.codigo)} · ${esc(nombreParalelo(a.paraleloId))}</div></button>`).join('');
  const buscadorHTML = tarjeta('Buscar alumno', `<input id="k-q" oninput="filtrarAlumnosKardex()" placeholder="Nombre, curso o código…" class="${INP} mb-3"><div id="k-lista" class="max-h-[65vh] space-y-0.5 overflow-y-auto">${lista}</div>`);
  const detalle = aid ? kardexDetalle(aid, p) : tarjeta('', vacio('🗂️', 'Elige un alumno para ver su kardex.'));
  return encabezado('Kardex', 'Historial de faltas, atrasos, licencias y tareas no hechas. Solo la dirección puede verlo.', ['CU-24', 'CU-25'])
    + `<div class="grid items-start gap-4 lg:grid-cols-[18rem_1fr]">${buscadorHTML}<div>${detalle}</div></div>`;
}
function filtrarAlumnosKardex() {
  const q = $('k-q').value.toLowerCase().trim();
  document.querySelectorAll('#k-lista button').forEach(b => { b.style.display = b.dataset.filtro.includes(q) ? '' : 'none'; });
}
function filtroKardex(k, v) { UI.params = { ...UI.params, [k]: v }; render(); }
function filtrarKardex(items, p) {
  const per = p.periodo && gestionVigente()?.periodos.find(x => x.id === p.periodo);
  return items.filter(i => (!per || (i.fecha >= per.inicio && i.fecha <= per.fin))
    && (!p.tipo || i.tipo === p.tipo || i.original === p.tipo)
    && (!p.materia || i.materiaId === p.materia));
}
function tipoKardexHTML(i) {
  if (i.anulado) return `<span class="line-through opacity-60">${badgeTipo('T')}</span> ${badge('Anulada', 'gris')}`;
  if (i.correcciones.length && i.original !== i.tipo) return `<span class="line-through opacity-60">${badgeTipo(i.original)}</span> → ${badgeTipo(i.tipo)}`;
  return badgeTipo(i.tipo);
}
function obsKardex(i) {
  if (i.anulado) return `Anulada: ${esc(i.anulado.motivo)}`;
  if (i.correcciones.length) return i.correcciones.map(c => `Corregido por ${esc(nombreUsuario(c.autorId))} el ${fmtFechaCorta(c.fecha)}: ${esc(c.motivo)}`).join('<br>');
  return esc(i.detalle || '');
}
function kardexDetalle(aid, p) {
  const a = alumno(aid); const todos = kardexAlumno(aid);
  const items = filtrarKardex(todos, p); const t = totalesKardex(items);
  const g = gestionVigente();
  const materias = [...new Set(todos.map(i => i.materiaId))];
  const sel = (k, opciones, etiqueta) => `<select onchange="filtroKardex('${k}',this.value)" class="${INP} w-auto"><option value="">${etiqueta}</option>${opciones.map(([v, txt]) => `<option value="${v}" ${p[k] === v ? 'selected' : ''}>${esc(txt)}</option>`).join('')}</select>`;
  const filtros = `<div class="mb-4 flex flex-wrap gap-2">
    ${sel('periodo', (g?.periodos || []).map(x => [x.id, x.nombre]), 'Toda la gestión')}
    ${sel('tipo', ['F', 'A', 'L', 'T'].map(k => [k, TIPOS[k].t]), 'Todos los tipos')}
    ${sel('materia', materias.map(m => [m, nombreMateria(m)]), 'Todas las materias')}</div>`;
  const filas = items.map(i => ({
    attrs: i.anulado || i.tipo === 'P' ? 'style="background:#f8fafc"' : '',
    celdas: [`${fmtFechaCorta(i.fecha)}${i.hora ? `<div class="text-xs text-slate-400">${i.hora}</div>` : ''}`, esc(nombreMateria(i.materiaId)), tipoKardexHTML(i),
      `<span class="text-xs">${esc(nombreUsuario(i.autorId))}</span>`, `<span class="text-xs text-slate-600">${obsKardex(i)}</span>`],
  }));
  const tutores = tutoresDeAlumno(aid).map(x => esc(x.nombre)).join(', ') || 'Sin tutores';
  return tarjeta('', `<div class="flex flex-wrap items-start justify-between gap-3">
        <div class="flex items-center gap-3"><div class="grid h-12 w-12 place-items-center rounded-full bg-gradient-to-br from-indigo-500 to-violet-500 font-semibold text-white">${iniciales(a.nombre)}</div>
          <div><div class="text-lg font-semibold">${esc(a.nombre)}</div><div class="text-sm text-slate-500">${esc(a.codigo)} · ${esc(nombreParalelo(a.paraleloId))}${a.activo ? '' : ' · dado de baja'}</div><div class="text-xs text-slate-500">Tutores: ${tutores}</div></div></div>
        ${btn('🖨️ Exportar a PDF', `exportarKardexPDF('${aid}')`, 'sec')}</div>`, '', 'mb-4')
    + `<div class="mb-4 grid grid-cols-2 gap-3 sm:grid-cols-4">${kpi('Faltas', t.F, '', 'rojo')}${kpi('Atrasos', t.A, '', 'ambar')}${kpi('Licencias', t.L, '', 'azul')}${kpi('Tareas no hechas', t.T, '', 'violeta')}</div>`
    + tarjeta('Detalle', filtros + tabla(['Fecha', 'Materia', 'Tipo', 'Registró', 'Observación'], filas, 'Sin registros con estos filtros.')
      + '<p class="mt-3 text-xs text-slate-500">Los registros corregidos o anulados se muestran tachados, con el original y el motivo. No cuentan en los totales.</p>');
}

/* ---------- CU-25 Exportar el kardex a PDF ---------- */
function exportarKardexPDF(aid) {
  const w = window.open('', '_blank');
  if (!w) return toast('No se pudo generar el PDF: el navegador bloqueó la ventana. Permite las ventanas emergentes y vuelve a intentar.', 'error');
  w.document.write('<p style="font-family:sans-serif;padding:2rem;color:#475569">⏳ Generando el PDF en el worker (JasperReports)…</p>');
  auditar('Exportación de kardex a PDF', alumno(aid).nombre); guardar();
  setTimeout(() => {
    try {
      w.document.open(); w.document.write(htmlKardexPDF(aid)); w.document.close();
      setTimeout(() => w.print(), 400);
    } catch (err) {
      toast('Falló la generación del PDF. Vuelve a intentarlo.', 'error');
    }
  }, 900);
}
function htmlKardexPDF(aid) {
  const a = alumno(aid); const p = UI.params;
  const items = filtrarKardex(kardexAlumno(aid), p); const t = totalesKardex(items);
  const per = p.periodo && gestionVigente()?.periodos.find(x => x.id === p.periodo);
  const logo = S.colegio.logo
    ? `<img src="${S.colegio.logo}" style="height:64px;width:64px;object-fit:contain">`
    : `<div style="height:64px;width:64px;border-radius:12px;background:#f59e0b;color:#fff;display:flex;align-items:center;justify-content:center;font-weight:700;font-size:22px">${iniciales(S.colegio.nombre.replace(/^Unidad Educativa\s+/i, ''))}</div>`;
  const tipoTxt = i => i.anulado ? '<s>Tarea no hecha</s> (anulada)' : i.correcciones.length && i.original !== i.tipo ? `<s>${TIPOS[i.original].t}</s> → ${TIPOS[i.tipo].t}` : TIPOS[i.tipo].t;
  const filas = items.map(i => `<tr><td>${fmtFechaCorta(i.fecha)}<br><small>${i.hora}</small></td><td>${esc(nombreMateria(i.materiaId))}</td><td>${tipoTxt(i)}</td><td>${esc(nombreUsuario(i.autorId))}</td><td>${obsKardex(i)}</td></tr>`).join('')
    || '<tr><td colspan="5" style="text-align:center;color:#64748b">Sin registros</td></tr>';
  const filtros = [per ? per.nombre : 'Toda la gestión', p.tipo ? TIPOS[p.tipo].t : 'Todos los tipos', p.materia ? nombreMateria(p.materia) : 'Todas las materias'].join(' · ');
  return `<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><title>Kardex - ${esc(a.nombre)}</title>
  <style>
    body{font-family:Arial,Helvetica,sans-serif;color:#1e293b;margin:32px;font-size:12px}
    .mem{display:flex;gap:14px;align-items:center;border-bottom:3px solid #4f46e5;padding-bottom:10px}
    .mem b{font-size:17px} h1{font-size:18px;margin:20px 0 4px} .muted{color:#64748b}
    table{width:100%;border-collapse:collapse;margin-top:12px} th,td{border:1px solid #cbd5e1;padding:6px 8px;text-align:left;vertical-align:top}
    th{background:#eef2ff;font-size:11px;text-transform:uppercase} .tot{display:flex;gap:10px;margin-top:14px}
    .tot div{border:1px solid #cbd5e1;border-radius:6px;padding:6px 14px} .tot b{font-size:16px;display:block}
    .pie{margin-top:28px;font-size:10px;color:#64748b;border-top:1px solid #e2e8f0;padding-top:8px}
    @media print{body{margin:12mm}}
  </style></head><body>
  <div class="mem">${logo}<div><b>${esc(S.colegio.nombre)}</b><div class="muted">${esc(S.colegio.membrete)}</div></div></div>
  <h1>Kardex del alumno</h1>
  <div><b>${esc(a.nombre)}</b> · Código ${esc(a.codigo)} · ${esc(nombreParalelo(a.paraleloId))}</div>
  <div class="muted">Gestión ${gestionVigente()?.anio || ''} · Filtros: ${esc(filtros)}</div>
  <div class="tot"><div>Faltas<b>${t.F}</b></div><div>Atrasos<b>${t.A}</b></div><div>Licencias<b>${t.L}</b></div><div>Tareas no hechas<b>${t.T}</b></div></div>
  <table><thead><tr><th>Fecha</th><th>Materia</th><th>Tipo</th><th>Registró</th><th>Observación</th></tr></thead><tbody>${filas}</tbody></table>
  <div class="pie">Generado el ${fmtFechaLarga(hoy())} a las ${horaActual()} por ${esc(nombreUsuario(S.sesion.usuarioId))} · Documento de uso interno de la dirección.</div>
  </body></html>`;
}
