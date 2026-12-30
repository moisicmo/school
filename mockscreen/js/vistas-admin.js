/* ============================================================
   Panel web del administrativo
   CU-05 Usuarios internos · CU-07 Gestión y periodos · CU-08 Niveles, cursos y paralelos
   CU-09 Materias · CU-10 Asignación docente · CU-11 Horario por bloques
   CU-12 Alumnos · CU-13 Tutores · CU-14 Importar desde Excel
   CU-15 Datos del colegio · CU-16 Enlace externo
   ============================================================ */

Object.assign(VISTAS, {
  usuarios: { titulo: 'Usuarios internos', render: vUsuarios },
  gestion: { titulo: 'Gestión académica', render: vGestion },
  cursos: { titulo: 'Niveles, cursos y paralelos', render: vCursos },
  materias: { titulo: 'Materias', render: vMaterias },
  asignaciones: { titulo: 'Asignación docente', render: vAsignaciones },
  horario: { titulo: 'Horario de clases', render: vHorario },
  alumnos: { titulo: 'Alumnos', render: vAlumnos },
  tutores: { titulo: 'Tutores', render: vTutores },
  importar: { titulo: 'Importar desde Excel', render: vImportar },
  configuracion: { titulo: 'Configuración', render: vConfiguracion },
});

const btnMini = (t, a, extra = '') => btn(t, a, 'fant', '!px-2 !py-1 ' + extra);

/* ---------- CU-05 Usuarios internos ---------- */
function vUsuarios() {
  const filas = S.usuarios.filter(u => u.rol !== 'padre').map(u => ({
    attrs: `data-filtro="${esc((u.nombre + ' ' + u.usuario + ' ' + u.correo + ' ' + ROLES[u.rol]).toLowerCase())}"`,
    celdas: [
      `<div class="font-medium">${esc(u.nombre)}</div><div class="text-xs text-slate-500">@${esc(u.usuario)}</div>`,
      esc(u.correo), ROLES[u.rol],
      u.activo ? badge('Activo', 'verde') : badge('Desactivado', 'gris'),
      `<div class="flex flex-wrap gap-1">${btnMini('Editar', `formUsuario('${u.id}')`)}${btnMini('Restablecer contraseña', `restablecerUsuario('${u.id}')`)}${u.activo ? btnMini('Desactivar', `alternarUsuario('${u.id}')`, '!text-rose-600') : btnMini('Activar', `alternarUsuario('${u.id}')`)}</div>`,
    ],
  }));
  return encabezado('Usuarios internos', 'Profesores, regente, dirección y personal administrativo.', 'CU-05', btn('+ Nuevo usuario', 'formUsuario()'))
    + tarjeta('', buscador('t-usuarios', 'Buscar por nombre, usuario, correo o rol…') + tabla(['Usuario', 'Correo', 'Rol', 'Estado', ''], filas, 'No hay usuarios.', 't-usuarios'));
}
function formUsuario(id) {
  const u = id ? porId(S.usuarios, id) : { nombre: '', usuario: '', correo: '', rol: 'profesor' };
  const roles = ['profesor', 'regente', 'administrativo', 'direccion'];
  modal(id ? 'Editar usuario' : 'Nuevo usuario', `<form id="f-usu" onsubmit="return guardarUsuario(event,'${id || ''}')" class="space-y-3">
      ${campo('Nombre completo', `<input name="nombre" required value="${esc(u.nombre)}" class="${INP}">`)}
      <div class="grid grid-cols-2 gap-3">
        ${campo('Usuario', `<input name="usuario" required value="${esc(u.usuario)}" class="${INP}">`)}
        ${campo('Rol', `<select name="rol" class="${INP}">${roles.map(r => `<option value="${r}" ${u.rol === r ? 'selected' : ''}>${ROLES[r]}</option>`).join('')}</select>`)}
      </div>
      ${campo('Correo', `<input name="correo" type="email" required value="${esc(u.correo)}" class="${INP}">`)}
      ${id ? '' : '<p class="text-xs text-slate-500">Al guardar se enviará al correo un enlace para definir la contraseña. Un profesor necesita además asignaciones (CU-10) para ver cursos.</p>'}
      <div id="usu-error"></div></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Guardar', 'f-usu'));
}
function guardarUsuario(e, id) {
  const f = datosForm(e);
  const correo = f.correo.trim().toLowerCase(); const usuario = f.usuario.trim().toLowerCase();
  if (S.usuarios.some(x => x.id !== id && x.correo.toLowerCase() === correo)) return errorEn('usu-error', 'Ya existe un usuario con ese correo.');
  if (S.usuarios.some(x => x.id !== id && x.usuario.toLowerCase() === usuario)) return errorEn('usu-error', 'Ese nombre de usuario ya está en uso.');
  if (id) {
    Object.assign(porId(S.usuarios, id), { nombre: f.nombre.trim(), usuario, correo, rol: f.rol });
    auditar('Edición de usuario', usuario); toast('Usuario actualizado.', 'exito');
  } else {
    S.usuarios.push({ id: nid('u'), nombre: f.nombre.trim(), usuario, correo, rol: f.rol, clave: '1234', activo: true, estado: 'activo' });
    auditar('Alta de usuario', usuario);
    toast(`✉️ Enlace para definir la contraseña enviado a ${esc(correo)}.<br><span class="text-xs opacity-80">En el prototipo, la contraseña temporal es 1234.</span>`, 'exito');
  }
  guardar(); cerrarModal(); render();
  return false;
}
function alternarUsuario(id) {
  if (id === S.sesion.usuarioId) return toast('No puedes desactivar tu propia cuenta.', 'error');
  const u = porId(S.usuarios, id);
  u.activo = !u.activo;
  auditar(u.activo ? 'Activación de usuario' : 'Desactivación de usuario', u.usuario); guardar(); render();
  toast(u.activo ? 'Cuenta activada.' : 'Cuenta desactivada: ya no puede ingresar, pero sus registros se conservan.', 'exito');
}
function restablecerUsuario(id) {
  const u = porId(S.usuarios, id);
  S.tokens.push({ token: nid('tk'), usuarioId: u.id, usado: false, vence: Date.now() + 30 * 60000 });
  auditar('Envío de enlace de restablecimiento', u.usuario); guardar();
  toast(`✉️ Enlace para restablecer la contraseña enviado a ${esc(u.correo)} (como en CU-03).`, 'exito');
}

/* ---------- CU-07 Gestión académica y periodos ---------- */
function vGestion() {
  const actual = periodoDe(hoy());
  const tarjetas = S.gestiones.slice().sort((a, b) => b.anio - a.anio).map(g => {
    const estado = g.vigente ? badge('Vigente', 'verde') : g.cerrada ? badge('Cerrada · solo lectura', 'gris') : badge('No vigente', 'ambar');
    const acciones = g.cerrada ? '' : g.vigente ? btn('Cerrar gestión', `cerrarGestion('${g.id}')`, 'sec', '!py-1') : btn('Marcar como vigente', `marcarVigente('${g.id}')`, 'sec', '!py-1');
    const filas = g.periodos.map(p => [esc(p.nombre), fmtFechaCorta(p.inicio), fmtFechaCorta(p.fin), g.vigente && actual?.id === p.id ? badge('En curso', 'azul') : '']);
    return tarjeta(`Gestión ${g.anio} ${estado}`, `<p class="mb-3 text-sm text-slate-500">Del ${fmtFechaCorta(g.inicio)} al ${fmtFechaCorta(g.fin)}</p>` + tabla(['Periodo', 'Inicio', 'Fin', ''], filas), acciones, 'mb-4');
  }).join('');
  return encabezado('Gestión académica y periodos', 'El año escolar y sus periodos. Solo una gestión puede estar vigente a la vez.', 'CU-07', btn('+ Nueva gestión', 'formGestion()')) + tarjetas;
}
function formGestion() {
  const y = Math.max(...S.gestiones.map(g => g.anio), new Date().getFullYear()) + 1;
  const sugeridas = [[`${y}-02-01`, `${y}-05-14`], [`${y}-05-17`, `${y}-08-27`], [`${y}-08-30`, `${y}-12-10`]];
  const filas = [1, 2, 3].map(i => `<div class="grid grid-cols-3 gap-2">
      <input name="pn${i}" value="${['Primer', 'Segundo', 'Tercer'][i - 1]} trimestre" class="${INP}">
      <input name="pi${i}" type="date" value="${sugeridas[i - 1][0]}" class="${INP}">
      <input name="pf${i}" type="date" value="${sugeridas[i - 1][1]}" class="${INP}"></div>`).join('');
  modal('Nueva gestión', `<form id="f-ges" onsubmit="return guardarGestion(event)" class="space-y-3">
      <div class="grid grid-cols-3 gap-3">
        ${campo('Año', `<input name="anio" type="number" required value="${y}" class="${INP}">`)}
        ${campo('Inicio', `<input name="inicio" type="date" required value="${y}-02-01" class="${INP}">`)}
        ${campo('Fin', `<input name="fin" type="date" required value="${y}-12-10" class="${INP}">`)}
      </div>
      <div class="text-sm font-medium">Periodos <span class="text-xs font-normal text-slate-500">(nombre, inicio y fin; deja las fechas en blanco si no lo usas)</span></div>
      ${filas}<div id="ges-error"></div></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Guardar', 'f-ges'), 'max-w-2xl');
}
function guardarGestion(e) {
  const f = datosForm(e);
  if (S.gestiones.some(g => g.anio === +f.anio)) return errorEn('ges-error', `Ya existe la gestión ${esc(f.anio)}.`);
  if (f.fin <= f.inicio) return errorEn('ges-error', 'La fecha de fin debe ser posterior a la de inicio.');
  const periodos = [1, 2, 3].filter(i => f['pi' + i] && f['pf' + i])
    .map(i => ({ id: nid('pe'), nombre: f['pn' + i].trim() || `Periodo ${i}`, inicio: f['pi' + i], fin: f['pf' + i] }))
    .sort((a, b) => a.inicio.localeCompare(b.inicio));
  if (!periodos.length) return errorEn('ges-error', 'Define al menos un periodo con sus fechas.');
  for (let i = 0; i < periodos.length; i++) {
    const p = periodos[i];
    if (p.fin < p.inicio) return errorEn('ges-error', `"${esc(p.nombre)}": la fecha de fin es anterior a la de inicio.`);
    if (p.inicio < f.inicio || p.fin > f.fin) return errorEn('ges-error', `"${esc(p.nombre)}" está fuera de las fechas de la gestión.`);
    if (i && p.inicio <= periodos[i - 1].fin) return errorEn('ges-error', `"${esc(p.nombre)}" se superpone con "${esc(periodos[i - 1].nombre)}".`);
  }
  S.gestiones.push({ id: nid('g'), anio: +f.anio, inicio: f.inicio, fin: f.fin, vigente: false, cerrada: false, periodos });
  auditar('Alta de gestión', f.anio); guardar(); cerrarModal(); render();
  toast('Gestión creada. Márcala como vigente cuando corresponda.', 'exito');
  return false;
}
function marcarVigente(id) {
  const otra = gestionVigente();
  if (otra) return toast(`Ya hay otra gestión vigente (${otra.anio}). Ciérrala primero.`, 'error');
  porId(S.gestiones, id).vigente = true;
  auditar('Gestión vigente', id); guardar(); render(); toast('Gestión marcada como vigente.', 'exito');
}
function cerrarGestion(id) {
  if (!confirm('Al cerrar la gestión queda en modo lectura; sus registros siguen visibles en el kardex. ¿Continuar?')) return;
  const g = porId(S.gestiones, id); g.vigente = false; g.cerrada = true;
  auditar('Cierre de gestión', g.anio); guardar(); render(); toast(`Gestión ${g.anio} cerrada.`, 'exito');
}

/* ---------- CU-08 Niveles, cursos y paralelos ---------- */
function vCursos() {
  const g = gestionVigente();
  const aviso = g ? '' : alerta('No hay una gestión vigente. Activa una en Gestión académica (CU-07) para registrar cursos.', 'aviso', 'mb-4');
  const niveles = S.niveles.map(n => {
    const cursos = S.cursos.filter(c => c.nivelId === n.id);
    const cuerpo = cursos.length ? cursos.map(c => {
      const pars = S.paralelos.filter(p => p.cursoId === c.id);
      return `<div class="flex flex-wrap items-center gap-2 border-b border-slate-100 py-3 last:border-0">
        <div class="w-44 font-medium">${esc(c.nombre)}</div>
        ${pars.map(p => `<span class="inline-flex items-center gap-1 rounded-lg border border-slate-200 bg-slate-50 px-2 py-1 text-sm">Paralelo ${esc(p.nombre)} <span class="text-xs text-slate-500">· ${alumnosDeParalelo(p.id).length} alumnos</span><button onclick="eliminarParalelo('${p.id}')" title="Eliminar paralelo" class="ml-1 text-slate-400 hover:text-rose-600">×</button></span>`).join('')}
        ${g ? btnMini('+ Paralelo', `pedirTexto('crearParalelo','${c.id}')`) : ''}</div>`;
    }).join('') : '<p class="text-sm text-slate-500">Sin cursos.</p>';
    return tarjeta(esc(n.nombre), cuerpo, g ? btn('+ Curso', `pedirTexto('crearCurso','${n.id}')`, 'sec', '!py-1') : '', 'mb-4');
  }).join('');
  return encabezado('Niveles, cursos y paralelos', `Estructura del colegio${g ? ` para la gestión ${g.anio}` : ''}.`, 'CU-08', g ? btn('+ Nivel', "pedirTexto('crearNivel')") : '') + aviso + niveles;
}
const PEDIR = {
  crearNivel: ['Nuevo nivel', 'Nombre del nivel (por ejemplo, Inicial)'],
  crearCurso: ['Nuevo curso', 'Nombre del curso (por ejemplo, 2do de Secundaria)'],
  crearParalelo: ['Nuevo paralelo', 'Nombre del paralelo (A, B, C…)'],
};
function pedirTexto(accion, param = '') {
  const [t, l] = PEDIR[accion];
  modal(t, `<form id="f-txt" onsubmit="return enviarTexto(event,'${accion}','${param}')">${campo(l, `<input name="valor" required class="${INP}">`)}<div id="txt-error" class="mt-2"></div></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Guardar', 'f-txt'));
  setTimeout(() => document.querySelector('#f-txt input')?.focus(), 50);
}
function enviarTexto(e, accion, param) {
  const v = datosForm(e).valor.trim();
  const err = window[accion](v, param);
  if (err) return errorEn('txt-error', err);
  auditar(PEDIR[accion][0], v); guardar(); cerrarModal(); render(); toast('Guardado.', 'exito');
  return false;
}
function crearNivel(v) {
  if (S.niveles.some(n => n.nombre.toLowerCase() === v.toLowerCase())) return 'Ya existe un nivel con ese nombre.';
  S.niveles.push({ id: nid('n'), nombre: v });
}
function crearCurso(v, nivelId) {
  if (S.cursos.some(c => c.nivelId === nivelId && c.nombre.toLowerCase() === v.toLowerCase())) return 'Ya existe ese curso en el nivel.';
  S.cursos.push({ id: nid('c'), nivelId, nombre: v });
}
function crearParalelo(v, cursoId) {
  v = v.toUpperCase();
  if (S.paralelos.some(p => p.cursoId === cursoId && p.nombre === v)) return `El paralelo ${esc(v)} ya existe en este curso.`;
  S.paralelos.push({ id: nid('pa'), cursoId, nombre: v });
}
function eliminarParalelo(id) {
  const n = alumnosDeParalelo(id).length;
  if (n) return toast(`No se puede eliminar ${esc(nombreParalelo(id))}: tiene ${n} alumnos. Primero cámbialos de curso (CU-12).`, 'error');
  if (!confirm(`¿Eliminar ${nombreParalelo(id)}? También se quitarán su horario y sus asignaciones.`)) return;
  auditar('Eliminación de paralelo', nombreParalelo(id));
  S.paralelos = S.paralelos.filter(p => p.id !== id);
  S.horario = S.horario.filter(h => h.paraleloId !== id);
  S.asignaciones = S.asignaciones.filter(a => a.paraleloId !== id);
  guardar(); render(); toast('Paralelo eliminado.', 'exito');
}

/* ---------- CU-09 Materias ---------- */
const registrosMateria = mid => S.listas.filter(l => l.materiaId === mid).length + S.tareas.filter(t => t.materiaId === mid).length;
function vMaterias() {
  const cuerpo = S.niveles.map(n => {
    const ms = S.materias.filter(m => m.nivelId === n.id);
    return `<h3 class="mb-2 mt-6 text-sm font-semibold uppercase tracking-wide text-slate-500 first:mt-0">${esc(n.nombre)}</h3>`
      + tabla(['Materia', 'Estado', 'Uso', ''], ms.map(m => {
        const r = registrosMateria(m.id);
        return [esc(m.nombre), m.activa ? badge('Activa', 'verde') : badge('Inactiva', 'gris'), `<span class="text-xs text-slate-500">${r} registro(s)</span>`,
          m.activa ? btnMini(r ? 'Desactivar' : 'Eliminar', `quitarMateria('${m.id}')`, '!text-rose-600') : btnMini('Reactivar', `reactivarMateria('${m.id}')`)];
      }), 'Sin materias.');
  }).join('');
  return encabezado('Materias', 'Catálogo de materias por nivel. Las que tienen registros se desactivan en lugar de borrarse.', 'CU-09', btn('+ Nueva materia', 'formMateria()')) + tarjeta('', cuerpo);
}
function formMateria() {
  modal('Nueva materia', `<form id="f-mat" onsubmit="return guardarMateria(event)" class="space-y-3">
      ${campo('Nombre', `<input name="nombre" required class="${INP}">`)}
      ${campo('Nivel', `<select name="nivelId" class="${INP}">${S.niveles.map(n => `<option value="${n.id}">${esc(n.nombre)}</option>`).join('')}</select>`)}
      <div id="mat-error"></div></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Guardar', 'f-mat'));
}
function guardarMateria(e) {
  const f = datosForm(e); const nombre = f.nombre.trim();
  if (S.materias.some(m => m.nivelId === f.nivelId && m.nombre.toLowerCase() === nombre.toLowerCase())) return errorEn('mat-error', 'Esa materia ya existe en el nivel.');
  S.materias.push({ id: nid('m'), nombre, nivelId: f.nivelId, activa: true });
  auditar('Alta de materia', nombre); guardar(); cerrarModal(); render();
  toast('Materia guardada. Ya puedes asignarle docentes (CU-10).', 'exito');
  return false;
}
function quitarMateria(id) {
  const m = porId(S.materias, id);
  if (registrosMateria(id)) {
    m.activa = false; toast('Materia desactivada: el historial se conserva.', 'exito');
  } else {
    if (!confirm(`¿Eliminar ${m.nombre}? No tiene registros.`)) return;
    S.materias = S.materias.filter(x => x.id !== id);
    S.horario = S.horario.filter(h => h.materiaId !== id);
    S.asignaciones = S.asignaciones.filter(a => a.materiaId !== id);
    toast('Materia eliminada.', 'exito');
  }
  auditar('Baja de materia', m.nombre); guardar(); render();
}
function reactivarMateria(id) { porId(S.materias, id).activa = true; guardar(); render(); toast('Materia reactivada.', 'exito'); }

/* ---------- CU-10 Asignación docente ---------- */
function vAsignaciones() {
  const profes = S.usuarios.filter(u => u.rol === 'profesor' && u.activo);
  const cards = S.paralelos.map(p => {
    const filas = materiasDeNivel(nivelDeParalelo(p.id)).map(m => {
      const a = asignacionVigente(p.id, m.id);
      const hist = S.asignaciones.filter(x => x.paraleloId === p.id && x.materiaId === m.id && x.hasta);
      return [esc(m.nombre),
        `<select onchange="cambiarAsignacion('${p.id}','${m.id}',this.value)" class="${INP} max-w-xs"><option value="">— Sin docente —</option>${profes.map(u => `<option value="${u.id}" ${a?.profesorId === u.id ? 'selected' : ''}>${esc(u.nombre)}</option>`).join('')}</select>`,
        a ? `<span class="text-xs text-slate-500">desde ${fmtFechaCorta(a.desde)}</span>` : badge('Pendiente', 'ambar'),
        hist.length ? `<span class="cursor-help text-xs text-slate-500 underline decoration-dotted" title="${esc(hist.map(h => `${nombreUsuario(h.profesorId)} (hasta ${h.hasta})`).join(', '))}">${hist.length} anterior(es)</span>` : ''];
    });
    return tarjeta(esc(nombreParalelo(p.id)), tabla(['Materia', 'Docente', 'Vigencia', 'Historial'], filas, 'El nivel no tiene materias activas.'), '', 'mb-4');
  }).join('');
  return encabezado('Asignación docente', 'Qué profesor dicta cada materia en cada paralelo. Define lo que cada profesor puede ver y registrar.', 'CU-10') + cards;
}
function cambiarAsignacion(pid, mid, profId) {
  if (profId) {
    // No debe generar choques con el horario de otros paralelos
    const choque = S.horario.filter(h => h.paraleloId === pid && h.materiaId === mid).find(h =>
      S.horario.some(x => x.paraleloId !== pid && x.dia === h.dia && x.bloqueId === h.bloqueId && profesorDe(x.paraleloId, x.materiaId) === profId));
    if (choque) { toast(`Choque de horario: ${esc(nombreUsuario(profId))} ya tiene otra clase el ${DIAS[choque.dia]} a las ${bloque(choque.bloqueId).inicio}.`, 'error'); return render(); }
  }
  const a = asignacionVigente(pid, mid);
  if (a) a.hasta = hoy(); // se cierra con fecha; los registros pasados conservan su autor
  if (profId) S.asignaciones.push({ id: nid('as'), paraleloId: pid, materiaId: mid, profesorId: profId, desde: hoy(), hasta: null });
  auditar('Asignación docente', `${nombreParalelo(pid)} · ${nombreMateria(mid)} → ${profId ? nombreUsuario(profId) : 'sin docente'}`);
  guardar(); render();
  toast(profId ? `${esc(nombreUsuario(profId))} ahora puede ver y registrar en ${esc(nombreMateria(mid))} de ${esc(nombreParalelo(pid))}.` : 'Asignación cerrada.', 'exito');
}

/* ---------- CU-11 Horario por bloques ---------- */
function vHorario(p) {
  const pid = porId(S.paralelos, p.paraleloId) ? p.paraleloId : S.paralelos[0]?.id;
  if (!pid) return encabezado('Horario de clases', '', 'CU-11') + alerta('Primero crea paralelos (CU-08).', 'aviso');
  const ms = materiasDeNivel(nivelDeParalelo(pid));
  const bloques = S.bloques.slice().sort((a, b) => a.inicio.localeCompare(b.inicio));
  const filas = bloques.map(b => [`<div class="font-mono text-xs text-slate-600">${b.inicio}<br>${b.fin}</div>`, ...[1, 2, 3, 4, 5].map(d => {
    const h = S.horario.find(x => x.paraleloId === pid && x.dia === d && x.bloqueId === b.id);
    const prof = h && profesorDe(pid, h.materiaId);
    return `<select onchange="asignarBloque('${pid}',${d},'${b.id}',this.value)" class="w-full min-w-[8rem] rounded-md border px-2 py-1 text-xs ${h ? 'border-indigo-200 bg-indigo-50' : 'border-slate-200 bg-white'}">
        <option value="">— Libre —</option>${ms.map(m => `<option value="${m.id}" ${h?.materiaId === m.id ? 'selected' : ''}>${esc(m.nombre)}</option>`).join('')}</select>
      <div class="mt-0.5 truncate text-[11px] text-slate-500">${prof ? esc(nombreUsuario(prof)) : h ? '<span class="text-rose-600">Sin docente</span>' : '&nbsp;'}</div>`;
  })]);
  const sel = `<select onchange="ir('horario',{paraleloId:this.value})" class="${INP} w-auto">${S.paralelos.map(x => `<option value="${x.id}" ${x.id === pid ? 'selected' : ''}>${esc(nombreParalelo(x.id))}</option>`).join('')}</select>`;
  const filasBloques = bloques.map((b, i) => [i + 1, b.inicio, b.fin, `${S.horario.filter(h => h.bloqueId === b.id).length} clases`, btnMini('Quitar', `quitarBloque('${b.id}')`, '!text-rose-600')]);
  return encabezado('Horario de clases', 'Horario semanal de cada paralelo. El docente se toma de la asignación (CU-10) y no puede tener dos clases en el mismo bloque.', 'CU-11', sel)
    + tarjeta(`Horario de ${esc(nombreParalelo(pid))}`, tabla(['Bloque', 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes'], filas, 'Define primero los bloques horarios.'), '', 'mb-4')
    + tarjeta('Bloques horarios del colegio', tabla(['N.º', 'Inicio', 'Fin', 'Uso', ''], filasBloques, 'Sin bloques.'), btn('+ Bloque', 'formBloque()', 'sec', '!py-1'));
}
function asignarBloque(pid, d, bid, mid) {
  const actual = S.horario.find(x => x.paraleloId === pid && x.dia === d && x.bloqueId === bid);
  if (!mid) {
    if (actual) S.horario = S.horario.filter(x => x !== actual);
    guardar(); render(); toast('Bloque liberado.', 'exito'); return;
  }
  const prof = profesorDe(pid, mid);
  if (!prof) { toast(`${esc(nombreMateria(mid))} no tiene docente en este paralelo. Asígnalo primero (CU-10).`, 'error'); return render(); }
  const choque = S.horario.find(x => x.dia === d && x.bloqueId === bid && x.paraleloId !== pid && profesorDe(x.paraleloId, x.materiaId) === prof);
  if (choque) {
    toast(`Choque de horario: ${esc(nombreUsuario(prof))} ya tiene ${esc(nombreMateria(choque.materiaId))} en ${esc(nombreParalelo(choque.paraleloId))} el ${DIAS[d]} a las ${bloque(bid).inicio}. No se guardó el bloque.`, 'error');
    return render();
  }
  if (actual) actual.materiaId = mid;
  else S.horario.push({ id: nid('h'), paraleloId: pid, dia: d, bloqueId: bid, materiaId: mid });
  auditar('Horario', `${nombreParalelo(pid)} ${DIAS[d]} ${bloque(bid).inicio} → ${nombreMateria(mid)}`);
  guardar(); render(); toast('Bloque guardado.', 'exito');
}
function formBloque() {
  modal('Nuevo bloque horario', `<form id="f-blo" onsubmit="return guardarBloque(event)" class="grid grid-cols-2 gap-3">
      ${campo('Inicio', `<input name="inicio" type="time" required class="${INP}">`)}${campo('Fin', `<input name="fin" type="time" required class="${INP}">`)}
      <div id="blo-error" class="col-span-2"></div></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Guardar', 'f-blo'));
}
function guardarBloque(e) {
  const f = datosForm(e);
  if (f.fin <= f.inicio) return errorEn('blo-error', 'La hora de fin debe ser posterior a la de inicio.');
  const cruce = S.bloques.find(b => b.inicio < f.fin && f.inicio < b.fin);
  if (cruce) return errorEn('blo-error', `Se superpone con el bloque ${cruce.inicio}–${cruce.fin}.`);
  S.bloques.push({ id: nid('b'), inicio: f.inicio, fin: f.fin });
  guardar(); cerrarModal(); render(); toast('Bloque agregado.', 'exito');
  return false;
}
function quitarBloque(id) {
  const n = S.horario.filter(h => h.bloqueId === id).length;
  if (!confirm(n ? `El bloque tiene ${n} clases en el horario. ¿Quitarlo de todas formas?` : '¿Quitar el bloque?')) return;
  S.bloques = S.bloques.filter(b => b.id !== id);
  S.horario = S.horario.filter(h => h.bloqueId !== id);
  guardar(); render(); toast('Bloque quitado.', 'exito');
}

/* ---------- CU-12 Alumnos ---------- */
function vAlumnos() {
  const filas = S.alumnos.slice().sort((a, b) => a.nombre.localeCompare(b.nombre)).map(a => ({
    attrs: `data-filtro="${esc((a.nombre + ' ' + a.codigo + ' ' + nombreParalelo(a.paraleloId)).toLowerCase())}" data-grupo="${a.paraleloId}"`,
    celdas: [
      `<span class="font-mono text-xs">${esc(a.codigo)}</span>`,
      `<div class="font-medium">${esc(a.nombre)}</div><div class="text-xs text-slate-500">${tutoresDeAlumno(a.id).map(t => esc(t.nombre)).join(', ') || '<span class="text-amber-700">Sin tutores</span>'}</div>`,
      esc(nombreParalelo(a.paraleloId)),
      a.activo ? badge('Activo', 'verde') : badge(`Baja desde ${fmtFechaCorta(a.fechaBaja)}`, 'gris'),
      `<div class="flex flex-wrap gap-1">${btnMini('Editar', `formAlumno('${a.id}')`)}${a.activo
        ? btnMini('Cambiar de curso', `formCambioCurso('${a.id}')`) + btnMini('Dar de baja', `formBaja('${a.id}')`, '!text-rose-600')
        : btnMini('Reincorporar', `reincorporar('${a.id}')`)}</div>`,
    ],
  }));
  const sel = `<select id="t-alumnos-g" onchange="filtrarTabla('t-alumnos')" class="${INP} w-auto"><option value="">Todos los cursos</option>${S.paralelos.map(p => `<option value="${p.id}">${esc(nombreParalelo(p.id))}</option>`).join('')}</select>`;
  return encabezado('Alumnos', `${S.alumnos.filter(a => a.activo).length} alumnos activos.`, 'CU-12', btn('+ Nuevo alumno', 'formAlumno()'))
    + tarjeta('', buscador('t-alumnos', 'Buscar por nombre, código o curso…', sel) + tabla(['Código', 'Alumno', 'Curso', 'Estado', ''], filas, 'Sin alumnos.', 't-alumnos'));
}
const opcionesParalelo = sel => S.paralelos.map(p => `<option value="${p.id}" ${p.id === sel ? 'selected' : ''}>${esc(nombreParalelo(p.id))}</option>`).join('');
function formAlumno(id) {
  const a = id ? alumno(id) : { codigo: `EST-${String(S.alumnos.length + 1).padStart(3, '0')}`, nombre: '', paraleloId: S.paralelos[0]?.id };
  modal(id ? 'Editar alumno' : 'Nuevo alumno', `<form id="f-alu" onsubmit="return guardarAlumno(event,'${id || ''}')" class="space-y-3">
      <div class="grid grid-cols-3 gap-3">${campo('Código', `<input name="codigo" required value="${esc(a.codigo)}" class="${INP}">`)}<div class="col-span-2">${campo('Nombre completo', `<input name="nombre" required value="${esc(a.nombre)}" class="${INP}">`)}</div></div>
      ${id ? '' : campo('Curso y paralelo', `<select name="paraleloId" class="${INP}">${opcionesParalelo(a.paraleloId)}</select>`)}
      <div id="alu-error"></div></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Guardar', 'f-alu'));
}
function guardarAlumno(e, id) {
  const f = datosForm(e); const codigo = f.codigo.trim().toUpperCase();
  if (S.alumnos.some(a => a.id !== id && a.codigo.toUpperCase() === codigo)) return errorEn('alu-error', `Ya existe un alumno con el código ${esc(codigo)}.`);
  let a;
  if (id) { a = alumno(id); a.codigo = codigo; a.nombre = f.nombre.trim(); }
  else { a = { id: nid('a'), codigo, nombre: f.nombre.trim(), paraleloId: f.paraleloId, activo: true, historial: [] }; S.alumnos.push(a); }
  publicar('AlumnoActualizado', { alumnoId: a.id, texto: id ? 'edición' : 'alta' });
  auditar(id ? 'Edición de alumno' : 'Alta de alumno', a.nombre); guardar(); cerrarModal(); render();
  toast(id ? 'Alumno actualizado.' : 'Alumno registrado. Vincula a sus tutores en Tutores (CU-13).', 'exito');
  return false;
}
function formCambioCurso(id) {
  const a = alumno(id);
  modal(`Cambiar de curso · ${esc(a.nombre)}`, `<form id="f-cc" onsubmit="return guardarCambioCurso(event,'${id}')" class="space-y-3">
      <p class="text-sm text-slate-600">Curso actual: <b>${esc(nombreParalelo(a.paraleloId))}</b></p>
      ${campo('Nuevo curso y paralelo', `<select name="paraleloId" class="${INP}">${S.paralelos.filter(p => p.id !== a.paraleloId).map(p => `<option value="${p.id}">${esc(nombreParalelo(p.id))}</option>`).join('')}</select>`)}
      ${campo('Desde', `<input name="fecha" type="date" required value="${hoy()}" class="${INP}">`)}
      <p class="text-xs text-slate-500">Sus registros anteriores se conservan en su kardex.</p></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Cambiar', 'f-cc'));
}
function guardarCambioCurso(e, id) {
  const f = datosForm(e); const a = alumno(id);
  a.historial.push({ paraleloId: a.paraleloId, hasta: f.fecha });
  a.paraleloId = f.paraleloId;
  publicar('AlumnoActualizado', { alumnoId: id, texto: `cambio de curso a ${nombreParalelo(f.paraleloId)}` });
  auditar('Cambio de curso', a.nombre); guardar(); cerrarModal(); render(); toast('Cambio de curso registrado.', 'exito');
  return false;
}
function formBaja(id) {
  const a = alumno(id);
  modal(`Dar de baja · ${esc(a.nombre)}`, `<form id="f-baja" onsubmit="return guardarBaja(event,'${id}')" class="space-y-3">
      ${campo('Fecha de baja', `<input name="fecha" type="date" required value="${hoy()}" class="${INP}">`)}
      ${campo('Motivo', `<input name="motivo" required class="${INP}">`)}
      <p class="text-xs text-slate-500">Deja de aparecer en las listas; su kardex se conserva.</p></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Dar de baja', 'f-baja', 'peligro'));
}
function guardarBaja(e, id) {
  const f = datosForm(e); const a = alumno(id);
  a.activo = false; a.fechaBaja = f.fecha; a.motivoBaja = f.motivo.trim();
  publicar('AlumnoActualizado', { alumnoId: id, texto: 'baja' });
  auditar('Baja de alumno', a.nombre); guardar(); cerrarModal(); render(); toast('Alumno dado de baja.', 'exito');
  return false;
}
function reincorporar(id) {
  const a = alumno(id); a.activo = true; a.fechaBaja = null;
  publicar('AlumnoActualizado', { alumnoId: id, texto: 'reincorporación' });
  guardar(); render(); toast('Alumno reincorporado.', 'exito');
}

/* ---------- CU-13 Tutores y vínculos ---------- */
function vTutores() {
  const filas = S.tutores.slice().sort((a, b) => a.nombre.localeCompare(b.nombre)).map(t => {
    const u = porId(S.usuarios, t.usuarioId); const vs = S.vinculos.filter(v => v.tutorId === t.id);
    return {
      attrs: `data-filtro="${esc((t.nombre + ' ' + t.documento + ' ' + vs.map(v => alumno(v.alumnoId)?.nombre).join(' ')).toLowerCase())}"`,
      celdas: [
        `<div class="font-medium">${esc(t.nombre)}</div><div class="text-xs text-slate-500">CI ${esc(t.documento)}</div>`,
        `<div class="text-xs">${esc(t.correo || '—')}<br>${esc(t.celular || '—')}</div>`,
        `<div class="flex flex-wrap gap-1">${vs.map(v => `<span class="inline-flex items-center gap-1 rounded-full bg-slate-100 px-2 py-0.5 text-xs">${esc(alumno(v.alumnoId)?.nombre)} <span class="text-slate-400">(${esc(v.parentesco)})</span><button onclick="desvincular('${t.id}','${v.alumnoId}')" title="Desvincular" class="text-slate-400 hover:text-rose-600">×</button></span>`).join('') || '<span class="text-xs text-slate-400">Sin hijos vinculados</span>'}</div>`,
        u?.estado === 'pendiente' ? `${badge('Pendiente de activación', 'ambar')}<div class="mt-1 font-mono text-[11px] text-slate-500" title="Credencial inicial">${esc(u.usuario)} / ${esc(u.clave)}</div>` : badge('Activa', 'verde'),
        btnMini('+ Vincular hijo', `formTutor('${t.id}')`),
      ],
    };
  });
  return encabezado('Tutores', 'Padres, madres o tutores y su vínculo con los alumnos. Un alumno puede tener varios tutores y un tutor varios hijos.', 'CU-13', btn('+ Registrar tutor', 'formTutor()'))
    + tarjeta('', buscador('t-tutores', 'Buscar por nombre, documento o alumno…') + tabla(['Tutor', 'Contacto', 'Hijos vinculados', 'Cuenta', ''], filas, 'Sin tutores.', 't-tutores'));
}
function formTutor(tid) {
  const t = tid ? porId(S.tutores, tid) : null;
  const opAl = S.paralelos.map(p => `<optgroup label="${esc(nombreParalelo(p.id))}">${alumnosDeParalelo(p.id).map(a => `<option value="${a.id}">${esc(a.nombre)}</option>`).join('')}</optgroup>`).join('');
  modal(t ? `Vincular hijo · ${esc(t.nombre)}` : 'Registrar tutor', `<form id="f-tut" onsubmit="return guardarTutor(event)" class="space-y-3">
      <div class="flex items-end gap-2"><div class="flex-1">${campo('Documento de identidad', `<input name="documento" id="tut-doc" required value="${esc(t?.documento || '')}" ${t ? 'readonly' : 'onchange="buscarTutor()"'} class="${INP}">`)}</div>${t ? '' : btn('Buscar', 'buscarTutor()', 'sec')}</div>
      <div id="tut-datos">${t ? alerta(`Tutor existente: <b>${esc(t.nombre)}</b>. Solo se agregará el vínculo.`, 'info') : ''}</div>
      <div class="grid grid-cols-2 gap-3">
        ${campo('Alumno', `<select name="alumnoId" required class="${INP}">${opAl}</select>`)}
        ${campo('Parentesco', `<select name="parentesco" class="${INP}">${['Madre', 'Padre', 'Tutor/a', 'Abuelo/a', 'Otro'].map(x => `<option>${x}</option>`).join('')}</select>`)}
      </div>
      <div id="tut-error"></div></form>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Guardar', 'f-tut'));
  if (!t) buscarTutor(true);
}
function buscarTutor(inicial) {
  const doc = $('tut-doc').value.trim();
  const t = doc && S.tutores.find(x => x.documento === doc);
  $('tut-datos').innerHTML = t
    ? alerta(`Tutor existente: <b>${esc(t.nombre)}</b> (${hijosDeTutor(t.id).map(h => esc(h.nombre)).join(', ') || 'sin hijos'}). Solo se agregará el vínculo.`, 'info')
    : `${inicial || !doc ? '' : alerta('No se encontró un tutor con ese documento. Completa sus datos.', 'aviso')}
      <div class="mt-3 space-y-3">${campo('Nombre completo', `<input name="nombre" class="${INP}">`)}
      <div class="grid grid-cols-2 gap-3">${campo('Correo', `<input name="correo" type="email" class="${INP}">`)}${campo('Celular', `<input name="celular" class="${INP}">`)}</div></div>`;
}
function guardarTutor(e) {
  const f = datosForm(e); const doc = f.documento.trim();
  let t = S.tutores.find(x => x.documento === doc); let cred = null;
  if (!t) {
    if (!f.nombre?.trim()) { buscarTutor(); return errorEn('tut-error', 'Completa el nombre del nuevo tutor.'); }
    const correo = (f.correo || '').trim().toLowerCase();
    if (correo && S.usuarios.some(x => x.correo.toLowerCase() === correo)) return errorEn('tut-error', 'Ese correo ya está en uso por otra cuenta.');
    const u = { id: nid('u'), nombre: f.nombre.trim(), usuario: doc, correo: correo || `${doc}@sin-correo.test`, rol: 'padre', clave: 'ini' + Math.floor(1000 + Math.random() * 9000), activo: true, estado: 'pendiente' };
    t = { id: nid('t'), nombre: u.nombre, documento: doc, correo, celular: (f.celular || '').trim(), usuarioId: u.id };
    S.usuarios.push(u); S.tutores.push(t); cred = u; // cuenta en identidad, pendiente de activación
  }
  if (S.vinculos.some(v => v.tutorId === t.id && v.alumnoId === f.alumnoId)) return errorEn('tut-error', 'Ese vínculo ya existe.');
  S.vinculos.push({ tutorId: t.id, alumnoId: f.alumnoId, parentesco: f.parentesco });
  publicar('TutorVinculado', { tutorId: t.id, alumnoId: f.alumnoId, texto: t.nombre });
  auditar('Vínculo tutor-alumno', `${t.nombre} → ${alumno(f.alumnoId).nombre}`); guardar(); cerrarModal(); render();
  toast(cred ? `Tutor registrado y vinculado.<br><span class="text-xs">Credencial inicial: <b>${esc(cred.usuario)}</b> / <b>${esc(cred.clave)}</b></span>` : 'Vínculo agregado.', 'exito');
  return false;
}
function desvincular(tid, aid) {
  const t = porId(S.tutores, tid); const a = alumno(aid);
  if (!confirm(`¿Desvincular a ${t.nombre} de ${a.nombre}? Dejará de verlo y de recibir sus avisos.`)) return;
  S.vinculos = S.vinculos.filter(v => !(v.tutorId === tid && v.alumnoId === aid));
  auditar('Desvínculo tutor-alumno', `${t.nombre} → ${a.nombre}`); guardar(); render(); toast('Vínculo eliminado.', 'exito');
}

/* ---------- CU-14 Importar desde Excel ---------- */
const COLUMNAS_IMPORT = ['codigo', 'alumno', 'nivel', 'curso', 'paralelo', 'tutor_documento', 'tutor_nombre', 'tutor_celular', 'parentesco'];
const CSV_EJEMPLO = [
  COLUMNAS_IMPORT.join(','),
  'EST-101,Andrea Salinas,Secundaria,1ro de Secundaria,B,7012345,Julia Salinas,70155555,Madre',
  'EST-102,Bruno Céspedes,Secundaria,2do de Secundaria,A,7023456,Mario Céspedes,70166666,Padre',
  'EST-006,Diego Gutiérrez,Secundaria,1ro de Secundaria,A,4567890,Roberto Gutiérrez,70011223,Padre',
  'EST-103,Clara Ibáñez,Inicial,Pre-kínder,A,7034567,Laura Ibáñez,70177777,Madre',
  ',Sin Código,Primaria,5to de Primaria,A,,,,',
].join('\n');

function vImportar() {
  const imp = UI.importacion;
  let resultado = '<p class="text-sm text-slate-500">Aún no se importó ningún archivo.</p>';
  if (imp?.estado === 'procesando') {
    resultado = `<div class="space-y-2"><p class="text-sm">Procesando <b>${esc(imp.archivo)}</b> en el worker…</p>
      <div class="h-2 overflow-hidden rounded-full bg-slate-100"><div id="imp-barra" class="h-full bg-indigo-600 transition-all" style="width:${imp.progreso}%"></div></div>
      <p id="imp-txt" class="text-xs text-slate-500">${imp.progreso}%</p></div>`;
  } else if (imp?.estado === 'listo') {
    const r = imp.resumen;
    resultado = `${imp.simulado ? alerta('El prototipo solo lee archivos CSV; para .xlsx se procesó una planilla de ejemplo.', 'aviso', 'mb-3') : ''}
      <p class="mb-3 text-sm">Archivo: <b>${esc(imp.archivo)}</b></p>
      <div class="mb-3 grid grid-cols-3 gap-2">${kpi('Nuevas', r.nuevas, '', 'verde')}${kpi('Actualizadas', r.actualizadas, '', 'azul')}${kpi('Con error', r.errores.length, '', r.errores.length ? 'rojo' : 'gris')}</div>
      ${r.errores.length ? `<div class="text-sm font-medium">Filas omitidas</div>${tabla(['Fila', 'Motivo'], r.errores.map(x => [x.fila, esc(x.motivo)]))}<p class="mt-2 text-xs text-slate-500">Corrige estas filas y vuelve a subir el archivo.</p>` : ''}`;
  } else if (imp?.estado === 'error') {
    resultado = alerta(imp.mensaje, 'error');
  }
  return encabezado('Importar desde Excel', 'Carga de una sola vez alumnos, tutores y cursos. La importación corre en el worker para no hacer lenta la API.', 'CU-14')
    + `<div class="grid gap-4 lg:grid-cols-3">`
    + tarjeta('1. Descarga la plantilla', `<p class="mb-3 text-sm text-slate-600">Columnas: <code class="break-words text-xs">${COLUMNAS_IMPORT.join(', ')}</code></p>${btn('⬇️ Descargar plantilla (CSV)', 'descargarPlantilla()', 'sec')}<p class="mt-3 text-xs text-slate-500">El horario se importa con una hoja aparte, que este prototipo no incluye.</p>`)
    + tarjeta('2. Sube el archivo', `<p class="mb-3 text-sm text-slate-600">Formatos aceptados: .xlsx, .xls o .csv.</p><input type="file" accept=".xlsx,.xls,.csv,.txt" onchange="subirImportacion(this)" class="block w-full text-sm file:mr-3 file:rounded-lg file:border-0 file:bg-indigo-50 file:px-3 file:py-2 file:text-indigo-700"><p class="mt-3 text-xs text-slate-500">Consejo: sube la plantilla sin cambios para ver filas nuevas, actualizadas y con error.</p>`)
    + tarjeta('3. Resumen', resultado) + `</div>`;
}
function descargarPlantilla() {
  const blob = new Blob(['﻿' + CSV_EJEMPLO], { type: 'text/csv;charset=utf-8' });
  const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = 'plantilla-importacion.csv'; a.click();
  setTimeout(() => URL.revokeObjectURL(a.href), 1000);
}
function subirImportacion(input) {
  const file = input.files[0]; if (!file) return;
  const ext = file.name.split('.').pop().toLowerCase();
  if (!['xlsx', 'xls', 'csv'].includes(ext)) {
    UI.importacion = { estado: 'error', mensaje: `Formato inválido: "${esc(file.name)}". Usa la plantilla en .xlsx, .xls o .csv.` };
    return render();
  }
  if (ext === 'csv') {
    const r = new FileReader();
    r.onload = () => iniciarImportacion(file.name, String(r.result).replace(/^﻿/, ''), false);
    r.readAsText(file, 'utf-8');
  } else iniciarImportacion(file.name, CSV_EJEMPLO, true);
}
function parsearCSV(texto) {
  const sep = (texto.split('\n')[0].match(/;/g) || []).length > (texto.split('\n')[0].match(/,/g) || []).length ? ';' : ',';
  const filas = []; let fila = [], val = '', comillas = false;
  for (let i = 0; i < texto.length; i++) {
    const c = texto[i];
    if (comillas) {
      if (c === '"' && texto[i + 1] === '"') { val += '"'; i++; }
      else if (c === '"') comillas = false;
      else val += c;
    } else if (c === '"') comillas = true;
    else if (c === sep) { fila.push(val); val = ''; }
    else if (c === '\n') { fila.push(val); filas.push(fila); fila = []; val = ''; }
    else if (c !== '\r') val += c;
  }
  if (val || fila.length) { fila.push(val); filas.push(fila); }
  return filas;
}
function iniciarImportacion(nombre, texto, simulado) {
  const filas = parsearCSV(texto);
  const cab = (filas.shift() || []).map(c => c.trim().toLowerCase());
  const faltan = COLUMNAS_IMPORT.filter(c => !cab.includes(c));
  if (faltan.length) {
    UI.importacion = { estado: 'error', mensaje: `El archivo no tiene el formato de la plantilla. Faltan las columnas: ${esc(faltan.join(', '))}.` };
    return render();
  }
  const datos = filas.filter(f => f.some(c => c.trim())).map(f => Object.fromEntries(cab.map((c, i) => [c, (f[i] || '').trim()])));
  UI.importacion = { estado: 'procesando', archivo: nombre, progreso: 0, simulado };
  render();
  toast('Archivo recibido: la importación está en proceso.', 'info');
  let p = 0;
  const timer = setInterval(() => {
    p = Math.min(p + 20, 100);
    UI.importacion.progreso = p;
    const b = $('imp-barra'); if (b) { b.style.width = p + '%'; $('imp-txt').textContent = p + '%'; }
    if (p >= 100) {
      clearInterval(timer);
      UI.importacion = { estado: 'listo', archivo: nombre, simulado, resumen: aplicarImportacion(datos) };
      auditar('Importación desde Excel', nombre); guardar();
      if (UI.vista === 'importar') render();
      toast('Importación terminada.', 'exito');
    }
  }, 350);
}
function aplicarImportacion(datos) {
  const r = { nuevas: 0, actualizadas: 0, errores: [] }; const vistos = new Set();
  datos.forEach((d, i) => {
    const fila = i + 2;
    if (!d.codigo || !d.alumno) return r.errores.push({ fila, motivo: 'Faltan el código o el nombre del alumno.' });
    const codigo = d.codigo.toUpperCase();
    if (vistos.has(codigo)) return r.errores.push({ fila, motivo: `El código ${codigo} está repetido en el archivo.` });
    vistos.add(codigo);
    const nivel = S.niveles.find(n => n.nombre.toLowerCase() === d.nivel.toLowerCase());
    if (!nivel) return r.errores.push({ fila, motivo: `El nivel "${d.nivel}" no existe. Créalo primero (CU-08).` });
    if (!d.curso || !d.paralelo) return r.errores.push({ fila, motivo: 'Faltan el curso o el paralelo.' });
    let curso = S.cursos.find(c => c.nivelId === nivel.id && c.nombre.toLowerCase() === d.curso.toLowerCase());
    if (!curso) { curso = { id: nid('c'), nivelId: nivel.id, nombre: d.curso }; S.cursos.push(curso); }
    let par = S.paralelos.find(p => p.cursoId === curso.id && p.nombre === d.paralelo.toUpperCase());
    if (!par) { par = { id: nid('pa'), cursoId: curso.id, nombre: d.paralelo.toUpperCase() }; S.paralelos.push(par); }
    let al = S.alumnos.find(a => a.codigo.toUpperCase() === codigo);
    if (al) {
      al.nombre = d.alumno;
      if (al.paraleloId !== par.id) { al.historial.push({ paraleloId: al.paraleloId, hasta: hoy() }); al.paraleloId = par.id; }
      r.actualizadas++;
    } else {
      al = { id: nid('a'), codigo, nombre: d.alumno, paraleloId: par.id, activo: true, historial: [] };
      S.alumnos.push(al); r.nuevas++;
    }
    publicar('AlumnoActualizado', { alumnoId: al.id, texto: 'importación' }, { silencioso: true });
    if (d.tutor_documento) {
      let t = S.tutores.find(x => x.documento === d.tutor_documento);
      if (!t) {
        const u = { id: nid('u'), nombre: d.tutor_nombre || 'Tutor sin nombre', usuario: d.tutor_documento, correo: `${d.tutor_documento}@sin-correo.test`, rol: 'padre', clave: 'ini' + d.tutor_documento.slice(-4), activo: true, estado: 'pendiente' };
        t = { id: nid('t'), nombre: u.nombre, documento: d.tutor_documento, correo: '', celular: d.tutor_celular, usuarioId: u.id };
        S.usuarios.push(u); S.tutores.push(t);
      }
      if (!S.vinculos.some(v => v.tutorId === t.id && v.alumnoId === al.id)) {
        S.vinculos.push({ tutorId: t.id, alumnoId: al.id, parentesco: d.parentesco || 'Tutor/a' });
        publicar('TutorVinculado', { tutorId: t.id, alumnoId: al.id, texto: t.nombre }, { silencioso: true });
      }
    }
  });
  return r;
}

/* ---------- CU-15 Datos del colegio · CU-16 Enlace externo ---------- */
function membreteHTML() {
  return `<div class="flex items-center gap-3 border-b-2 border-indigo-600 pb-2">${logoHTML('h-12 w-12 text-sm')}<div><div class="font-bold">${esc(S.colegio.nombre)}</div><div class="text-xs text-slate-500">${esc(S.colegio.membrete)}</div></div></div>`;
}
function vConfiguracion() {
  const c = S.colegio, en = S.enlace;
  return encabezado('Configuración', 'Datos del colegio y enlace externo. Los cambios se ven sin actualizar la app.', ['CU-15', 'CU-16']) + `<div class="grid gap-4 lg:grid-cols-2">`
    + tarjeta('Datos del colegio', `<form id="f-col" onsubmit="return guardarColegio(event)" class="space-y-3">
        ${campo('Nombre del colegio', `<input name="nombre" required value="${esc(c.nombre)}" class="${INP}">`)}
        ${campo('Membrete', `<textarea name="membrete" rows="2" class="${INP}">${esc(c.membrete)}</textarea>`, 'Aparece en el encabezado del kardex en PDF.')}
        ${campo('Logo', `<input name="logo" type="file" accept="image/png,image/jpeg,image/svg+xml" class="block w-full text-sm file:mr-3 file:rounded-lg file:border-0 file:bg-indigo-50 file:px-3 file:py-2 file:text-indigo-700">`, 'PNG, JPG o SVG de hasta 300 KB.')}
        <div id="col-error"></div>
        <div class="flex gap-2">${btnSubmit('Guardar datos', 'f-col')}${c.logo ? btn('Quitar logo', 'quitarLogo()', 'sec') : ''}</div></form>
        <div class="mt-5 rounded-lg border border-slate-200 p-4"><div class="mb-2 text-xs font-semibold uppercase text-slate-400">Vista previa del membrete</div>${membreteHTML()}</div>`)
    + tarjeta('Enlace externo', `<form id="f-enl" onsubmit="return guardarEnlace(event)" class="space-y-3">
        ${campo('URL', `<input name="url" required value="${esc(en.url)}" class="${INP}">`, 'Debe comenzar con https://')}
        ${campo('Texto del enlace', `<input name="texto" required value="${esc(en.texto)}" class="${INP}">`)}
        <label class="flex items-center gap-2 text-sm"><input type="checkbox" name="activo" ${en.activo ? 'checked' : ''} class="rounded"> Mostrar el enlace en la app y el panel</label>
        <div id="enl-error"></div>${btnSubmit('Guardar enlace', 'f-enl')}</form>
        <div class="mt-5 rounded-lg border border-slate-200 p-4 text-sm"><div class="mb-2 text-xs font-semibold uppercase text-slate-400">Vista previa · CU-17</div>
          ${en.activo ? `<a href="${esc(en.url)}" target="_blank" rel="noopener" class="text-indigo-700 underline">🔗 ${esc(en.texto)} ↗</a>` : '<span class="text-slate-400">El enlace está desactivado: no se muestra.</span>'}</div>
        <p class="mt-3 text-xs text-slate-500">Pendiente: a qué página llevará al inicio y en qué lugar de la app se mostrará.</p>`)
    + `</div>`;
}
function guardarColegio(e) {
  e.preventDefault();
  const fd = new FormData(e.target); const file = fd.get('logo');
  const aplicar = logo => {
    S.colegio.nombre = String(fd.get('nombre')).trim();
    S.colegio.membrete = String(fd.get('membrete')).trim();
    if (logo) S.colegio.logo = logo;
    auditar('Configuración del colegio', S.colegio.nombre); guardar(); render();
    toast('Datos del colegio guardados. Los próximos PDF usarán el nuevo membrete.', 'exito');
  };
  if (file && file.size) {
    if (!['image/png', 'image/jpeg', 'image/svg+xml'].includes(file.type)) return errorEn('col-error', 'Imagen no válida: usa PNG, JPG o SVG.');
    if (file.size > 300 * 1024) return errorEn('col-error', `La imagen pesa ${Math.round(file.size / 1024)} KB; el máximo es 300 KB.`);
    const r = new FileReader(); r.onload = () => aplicar(r.result); r.readAsDataURL(file);
  } else aplicar(null);
  return false;
}
function quitarLogo() { S.colegio.logo = null; guardar(); render(); toast('Logo quitado.', 'exito'); }
function guardarEnlace(e) {
  const f = datosForm(e); let url;
  try { url = new URL(f.url.trim()); } catch (err) { return errorEn('enl-error', 'La URL no es válida.'); }
  if (url.protocol !== 'https:') return errorEn('enl-error', 'La URL debe usar https.');
  S.enlace = { url: url.href, texto: f.texto.trim(), activo: !!f.activo };
  auditar('Enlace externo', url.href); guardar(); render();
  toast(S.enlace.activo ? 'Enlace guardado. Ya se muestra en la app y el panel.' : 'Enlace guardado y oculto.', 'exito');
  return false;
}
