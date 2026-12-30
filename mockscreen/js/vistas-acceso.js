/* ============================================================
   Acceso (módulo identidad)
   CU-01 Iniciar sesión · CU-02 Cerrar sesión · CU-03 Recuperar contraseña
   CU-04 Cambiar contraseña · CU-06 Activar cuenta de tutor
   CU-26 Registrar el celular para recibir avisos
   ============================================================ */

function vistaLogin() {
  const demo = [
    ['Padre de familia', 'rgutierrez', '1234'],
    ['Tutor en su primer ingreso', 'mlopez', 'inicio123'],
    ['Profesor (Matemática)', 'cmendoza', '1234'],
    ['Profesor (Física e Inglés)', 'jvargas', '1234'],
    ['Regente', 'regente', '1234'],
    ['Administrativo', 'admin', '1234'],
    ['Dirección', 'direccion', '1234'],
  ];
  return `<div class="grid min-h-screen lg:grid-cols-2">
    <div class="hidden flex-col justify-between bg-gradient-to-br from-indigo-700 via-indigo-600 to-violet-700 p-12 text-white lg:flex">
      <div class="flex items-center gap-3">${logoHTML('h-12 w-12 text-lg')}<div><div class="text-lg font-semibold">${esc(S.colegio.nombre)}</div><div class="text-sm text-indigo-200">Agenda digital escolar</div></div></div>
      <div>
        <h2 class="text-4xl font-bold leading-tight">La comunicación entre el colegio y las familias, en un solo lugar.</h2>
        <ul class="mt-8 space-y-3 text-indigo-100">
          <li>✅ Asistencia por clase, con aviso inmediato a los tutores</li>
          <li>📝 Registro de tareas no hechas</li>
          <li>🗂️ Kardex de cada alumno para la dirección</li>
          <li>📨 Comunicados con confirmación de lectura</li>
          <li>🗓️ Entrevistas entre profesores y familias</li>
        </ul>
      </div>
      <p class="text-xs text-indigo-200">Prototipo funcional · los datos se guardan solo en este navegador.</p>
    </div>
    <div class="flex items-center justify-center p-6">
      <div class="w-full max-w-sm">
        <div class="mb-6 flex items-center gap-3 lg:hidden">${logoHTML('h-10 w-10 text-sm')}<div class="font-semibold">${esc(S.colegio.nombre)}</div></div>
        <div class="mb-1">${cu('CU-01')}</div>
        <h1 class="text-2xl font-bold">Iniciar sesión</h1>
        <p class="mb-6 text-sm text-slate-500">Ingresa con tu usuario o tu correo.</p>
        <form id="f-login" onsubmit="return iniciarSesion(event)" class="space-y-4">
          ${campo('Usuario o correo', `<input name="usuario" required autocomplete="username" class="${INP}">`)}
          ${campo('Contraseña', `<input name="clave" type="password" required autocomplete="current-password" class="${INP}">`)}
          <div id="login-error"></div>
          <button class="w-full rounded-lg bg-indigo-600 py-2.5 text-sm font-semibold text-white hover:bg-indigo-700">Ingresar</button>
        </form>
        <div class="mt-3 flex items-center gap-2"><button onclick="abrirRecuperar()" class="text-sm text-indigo-700 hover:underline">¿Olvidaste tu contraseña?</button>${cu('CU-03')}</div>
        <div class="mt-8 rounded-xl border border-dashed border-slate-300 bg-white p-4">
          <div class="mb-2 text-xs font-semibold uppercase tracking-wide text-slate-500">Cuentas de demostración</div>
          ${demo.map(([r, us, c]) => `<button type="button" onclick="rellenarLogin('${us}','${c}')" class="flex w-full items-center justify-between gap-2 rounded-lg px-2 py-1.5 text-left text-sm hover:bg-slate-50"><span>${r}</span><span class="font-mono text-xs text-slate-500">${us} / ${c}</span></button>`).join('')}
          <p class="mt-2 text-[11px] text-slate-400">Toca una cuenta para completar el formulario.</p>
        </div>
      </div>
    </div></div>`;
}
function rellenarLogin(u, c) { const f = $('f-login'); f.usuario.value = u; f.clave.value = c; f.clave.focus(); }

function iniciarSesion(e) {
  const f = datosForm(e);
  const id = f.usuario.trim().toLowerCase();
  const u = S.usuarios.find(x => x.usuario.toLowerCase() === id || x.correo.toLowerCase() === id);
  // Mensaje genérico: no indica cuál dato falló (CU-01, 2a y 2b)
  if (!u || u.clave !== f.clave || !u.activo) {
    $('login-error').innerHTML = alerta('No se pudo iniciar sesión. Revisa tus datos e intenta de nuevo.', 'error');
    return false;
  }
  S.sesion = { usuarioId: u.id, desde: horaActual(), dispositivoId: null };
  UI.vista = null; UI.params = {}; UI.fecha = fechaBase();
  auditar('Inicio de sesión', u.usuario);
  guardar(); render();
  return false;
}

function cerrarSesion() {
  const u = usuarioActual();
  // Propuesta CU-02: al cerrar sesión se da de baja este dispositivo para los avisos push
  if (u?.rol === 'padre' && S.sesion.dispositivoId) {
    S.dispositivos = S.dispositivos.filter(d => d.id !== S.sesion.dispositivoId);
    toast('Este dispositivo fue dado de baja para los avisos push.', 'info');
  }
  auditar('Cierre de sesión', u?.usuario);
  S.sesion = null; UI.vista = null; UI.params = {};
  guardar(); cerrarModal(); render();
}

/* ---------- CU-03 Recuperar contraseña ---------- */
function abrirRecuperar() {
  modal('Recuperar contraseña', `<div class="mb-3">${cu('CU-03')}</div>
    <form id="f-rec" onsubmit="return solicitarRecuperacion(event)" class="space-y-3">
      <p class="text-sm text-slate-600">Ingresa el correo de tu cuenta. Te enviaremos un enlace de un solo uso, válido por 30 minutos.</p>
      ${campo('Correo', `<input name="correo" type="email" required placeholder="nombre@correo.test" class="${INP}">`, 'Prueba con roberto.gutierrez@correo.test')}
    </form><div id="rec-resultado" class="mt-4"></div>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Enviar enlace', 'f-rec'));
}
function solicitarRecuperacion(e) {
  const f = datosForm(e);
  const u = S.usuarios.find(x => x.correo.toLowerCase() === f.correo.trim().toLowerCase() && x.activo);
  let bandeja = `<div class="rounded-lg border border-dashed border-slate-300 p-3 text-xs text-slate-500">📭 Bandeja simulada: no llegó ningún correo (el correo no está registrado).</div>`;
  if (u) {
    const tk = { token: nid('tk'), usuarioId: u.id, usado: false, vence: Date.now() + 30 * 60000 };
    S.tokens.push(tk); guardar();
    bandeja = `<div class="rounded-lg border border-slate-200 bg-white p-3 text-sm shadow-sm">
      <div class="text-xs text-slate-400">✉️ Bandeja simulada de ${esc(u.correo)}</div>
      <div class="mt-1 font-medium">Restablece tu contraseña</div>
      <p class="text-slate-600">Usa este enlace para definir una nueva contraseña. Vence en 30 minutos.</p>
      ${btn('Abrir enlace →', `abrirEnlaceReset('${tk.token}')`, 'fant', '!px-0')}</div>`;
  }
  // Mismo mensaje exista o no el correo (CU-03, 1a)
  $('rec-resultado').innerHTML = alerta('Si el correo está registrado, recibirás un enlace para restablecer tu contraseña.', 'info')
    + `<div class="mt-3">${bandeja}</div><p class="mt-2 text-[11px] text-slate-400">La bandeja simulada solo existe en el prototipo.</p>`;
  return false;
}
function abrirEnlaceReset(token) {
  const tk = S.tokens.find(t => t.token === token);
  if (!tk || tk.usado || tk.vence < Date.now()) {
    modal('Enlace no válido', alerta('El enlace venció o ya fue usado. Inicia el proceso de nuevo.', 'error'), btn('Volver a empezar', 'abrirRecuperar()'));
    return;
  }
  modal('Nueva contraseña', `<form id="f-reset" onsubmit="return guardarReset(event,'${token}')" class="space-y-3">${camposClaveNueva()}</form><div id="reset-error" class="mt-3"></div>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Guardar contraseña', 'f-reset'));
}
function camposClaveNueva() {
  return campo('Nueva contraseña', `<input name="nueva" type="password" required autocomplete="new-password" class="${INP}">`, 'Mínimo 6 caracteres, con al menos un número.')
    + campo('Repite la nueva contraseña', `<input name="repetir" type="password" required autocomplete="new-password" class="${INP}">`);
}
function validarClave(n, r) {
  if (n.length < 6 || !/\d/.test(n)) return 'La contraseña debe tener al menos 6 caracteres y un número.';
  if (n !== r) return 'Las contraseñas no coinciden.';
  return null;
}
function guardarReset(e, token) {
  const f = datosForm(e);
  const tk = S.tokens.find(t => t.token === token);
  if (!tk || tk.usado || tk.vence < Date.now()) { abrirEnlaceReset(token); return false; }
  const err = validarClave(f.nueva, f.repetir);
  if (err) return errorEn('reset-error', err);
  const u = porId(S.usuarios, tk.usuarioId);
  u.clave = f.nueva; tk.usado = true;
  auditar('Restablecimiento de contraseña', u.usuario); guardar();
  modal('Contraseña actualizada', alerta('Tu contraseña fue actualizada y la anterior dejó de funcionar. Ya puedes iniciar sesión.', 'exito')
    + `<p class="mt-3 text-xs text-slate-500">Si vuelves a abrir el mismo enlace, verás que ya no es válido.</p>`, btn('Entendido', 'cerrarModal()'));
  return false;
}

/* ---------- CU-04 Cambiar contraseña ---------- */
function abrirCambiarClave() {
  modal('Cambiar contraseña', `<div class="mb-3">${cu('CU-04')}</div>
    <form id="f-clave" onsubmit="return cambiarClave(event)" class="space-y-3">
      ${campo('Contraseña actual', `<input name="actual" type="password" required autocomplete="current-password" class="${INP}">`)}
      ${camposClaveNueva()}
    </form><div id="clave-error" class="mt-3"></div>`,
    btn('Cancelar', 'cerrarModal()', 'sec') + btnSubmit('Cambiar contraseña', 'f-clave'));
}
function cambiarClave(e) {
  const f = datosForm(e); const u = usuarioActual();
  if (f.actual !== u.clave) return errorEn('clave-error', 'La contraseña actual no es correcta.');
  const err = validarClave(f.nueva, f.repetir);
  if (err) return errorEn('clave-error', err);
  u.clave = f.nueva;
  auditar('Cambio de contraseña', u.usuario); guardar(); cerrarModal();
  toast('Contraseña cambiada. El cambio quedó auditado.', 'exito');
  return false;
}

/* ---------- CU-06 Activar cuenta de tutor ---------- */
function vistaActivacion(u) {
  const t = tutorDeUsuario(u.id); const hijos = t ? hijosDeTutor(t.id) : [];
  return `<div class="flex min-h-screen items-center justify-center p-6"><div class="w-full max-w-md">
    <div class="mb-1">${cu('CU-06')}</div>
    <h1 class="text-2xl font-bold">Activa tu cuenta</h1>
    <p class="mb-5 text-sm text-slate-500">Hola, ${esc(u.nombre)}. Es tu primer ingreso: confirma tus datos y define tu propia contraseña.</p>
    ${tarjeta('', `<form id="f-act" onsubmit="return activarCuenta(event)" class="space-y-3">
      ${campo('Nombre', `<input value="${esc(u.nombre)}" disabled class="${INP}">`)}
      ${campo('Correo', `<input name="correo" type="email" required value="${esc(t?.correo || u.correo)}" class="${INP}">`)}
      ${campo('Celular', `<input name="celular" required value="${esc(t?.celular || '')}" class="${INP}">`)}
      <div class="rounded-lg bg-slate-50 p-3 text-sm"><div class="mb-1 text-xs font-semibold uppercase text-slate-500">Hijos vinculados por el colegio</div>
        ${hijos.map(h => `<div>🎒 ${esc(h.nombre)} · <span class="text-slate-500">${esc(nombreParalelo(h.paraleloId))}</span></div>`).join('') || '—'}</div>
      ${camposClaveNueva()}
      <div id="act-error"></div>
      <button class="w-full rounded-lg bg-indigo-600 py-2.5 text-sm font-semibold text-white hover:bg-indigo-700">Activar cuenta</button>
    </form>`)}
    <button onclick="cerrarSesion()" class="mt-4 text-sm text-slate-500 hover:underline">← Cancelar y volver al inicio</button>
  </div></div>`;
}
function activarCuenta(e) {
  const f = datosForm(e);
  const err = validarClave(f.nueva, f.repetir);
  if (err) return errorEn('act-error', err);
  const u = usuarioActual(); const t = tutorDeUsuario(u.id);
  const correo = f.correo.trim().toLowerCase();
  if (S.usuarios.some(x => x.id !== u.id && x.correo.toLowerCase() === correo)) return errorEn('act-error', 'Ese correo ya está en uso por otra cuenta.');
  u.clave = f.nueva; u.estado = 'activo'; u.correo = correo;
  if (t) { t.correo = correo; t.celular = f.celular.trim(); }
  auditar('Activación de cuenta de tutor', u.usuario); guardar();
  UI.vista = 'inicioPadre'; UI.params = {}; render();
  toast('¡Cuenta activada!', 'exito');
  setTimeout(pedirPermisoPush, 400);
  return false;
}

/* ---------- CU-26 Registrar el celular ---------- */
function pedirPermisoPush() {
  modal('Registrar este celular', `<div class="mb-3">${cu('CU-26')}</div>
    <div class="mx-auto max-w-xs rounded-2xl bg-slate-100 p-5 text-center">
      <div class="mx-auto mb-3 grid h-12 w-12 place-items-center rounded-xl bg-indigo-600 text-sm font-bold text-white">AE</div>
      <p class="text-sm font-medium">"Agenda Escolar" quiere enviarte notificaciones</p>
      <p class="mt-1 text-xs text-slate-500">Recibirás al instante las faltas, atrasos, tareas no hechas, comunicados y entrevistas de tus hijos.</p>
    </div>
    <p class="mt-3 text-center text-[11px] text-slate-400">Diálogo del sistema operativo simulado.</p>`,
    btn('No permitir', 'rechazarPush()', 'sec') + btn('Permitir', 'registrarDispositivo()'));
}
function registrarDispositivo() {
  const t = tutorDeUsuario(S.sesion.usuarioId); if (!t) return cerrarModal();
  const d = { id: nid('d'), tutorId: t.id, nombre: 'Este dispositivo', token: nid('push') };
  S.dispositivos.push(d); S.sesion.dispositivoId = d.id;
  auditar('Registro de dispositivo', t.nombre); guardar(); cerrarModal(); render();
  toast('Listo: recibirás los avisos en este dispositivo.', 'exito');
}
function rechazarPush() {
  cerrarModal();
  toast('Recibirás los avisos solo por correo y en la sección Avisos.', 'info');
}
