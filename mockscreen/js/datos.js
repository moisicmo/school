/* ============================================================
   Datos de demostración
   Se cargan la primera vez y al usar "Reiniciar datos demo".
   Los nombres, documentos y correos son ficticios.
   ============================================================ */

function semilla() {
  const base = fechaBase();
  const y = base.slice(0, 4);
  const U = (id, nombre, usuario, rol) => ({ id, nombre, usuario, correo: `${usuario}@colegio.test`, rol, clave: '1234', activo: true, estado: 'activo' });

  S = {
    colegio: { nombre: 'Unidad Educativa Nuevo Horizonte', membrete: 'Av. Principal 123 · Tel. 2-200-000 · La Paz, Bolivia', logo: null },
    enlace: { url: 'https://example.com/calificaciones', texto: 'Plataforma de calificaciones', activo: true },
    usuarios: [
      U('u-dir1', 'Patricia Salazar', 'direccion', 'direccion'),
      U('u-dir2', 'Elena Torrez', 'direccion2', 'direccion'),
      U('u-adm', 'Marco Paredes', 'admin', 'administrativo'),
      U('u-reg', 'Hugo Choque', 'regente', 'regente'),
      U('u-p1', 'Carla Mendoza', 'cmendoza', 'profesor'),
      U('u-p2', 'Luis Quispe', 'lquispe', 'profesor'),
      U('u-p3', 'Jorge Vargas', 'jvargas', 'profesor'),
      U('u-p4', 'Ana Rojas', 'arojas', 'profesor'),
    ],
    gestiones: [{
      id: 'g-actual', anio: +y, inicio: `${y}-02-02`, fin: `${y}-12-11`, vigente: true, cerrada: false,
      periodos: [
        { id: 'pe1', nombre: 'Primer trimestre', inicio: `${y}-02-02`, fin: `${y}-05-15` },
        { id: 'pe2', nombre: 'Segundo trimestre', inicio: `${y}-05-18`, fin: `${y}-08-28` },
        { id: 'pe3', nombre: 'Tercer trimestre', inicio: `${y}-08-31`, fin: `${y}-12-11` },
      ],
    }],
    niveles: [{ id: 'n1', nombre: 'Primaria' }, { id: 'n2', nombre: 'Secundaria' }],
    cursos: [{ id: 'c1', nivelId: 'n1', nombre: '5to de Primaria' }, { id: 'c2', nivelId: 'n2', nombre: '1ro de Secundaria' }],
    paralelos: [{ id: 'pa1', cursoId: 'c1', nombre: 'A' }, { id: 'pa2', cursoId: 'c2', nombre: 'A' }, { id: 'pa3', cursoId: 'c2', nombre: 'B' }],
    materias: [
      { id: 'm1', nombre: 'Matemática', nivelId: 'n1', activa: true },
      { id: 'm2', nombre: 'Lenguaje', nivelId: 'n1', activa: true },
      { id: 'm3', nombre: 'Ciencias Naturales', nivelId: 'n1', activa: true },
      { id: 'm4', nombre: 'Matemática', nivelId: 'n2', activa: true },
      { id: 'm5', nombre: 'Lenguaje', nivelId: 'n2', activa: true },
      { id: 'm6', nombre: 'Física', nivelId: 'n2', activa: true },
      { id: 'm7', nombre: 'Inglés', nivelId: 'n2', activa: true },
    ],
    asignaciones: [],
    bloques: [
      { id: 'b1', inicio: '08:00', fin: '08:45' },
      { id: 'b2', inicio: '08:45', fin: '09:30' },
      { id: 'b3', inicio: '09:45', fin: '10:30' },
      { id: 'b4', inicio: '10:30', fin: '11:15' },
    ],
    horario: [],
    alumnos: [],
    tutores: [],
    vinculos: [],
    listas: [],
    correcciones: [],
    licencias: [],
    tareas: [],
    avisos: [],
    dispositivos: [],
    comunicados: [],
    entrevistas: [],
    eventos: [],
    auditoria: [],
    tokens: [],
    pendientesEnvio: [],
    sesion: null,
  };

  // Asignación docente (CU-10)
  const desde = S.gestiones[0].inicio;
  const asig = (paraleloId, materiaId, profesorId) => S.asignaciones.push({ id: `as-${paraleloId}-${materiaId}`, paraleloId, materiaId, profesorId, desde, hasta: null });
  ['m1', 'm2', 'm3'].forEach(m => asig('pa1', m, 'u-p4'));
  ['pa2', 'pa3'].forEach(p => { asig(p, 'm4', 'u-p1'); asig(p, 'm5', 'u-p2'); asig(p, 'm6', 'u-p3'); asig(p, 'm7', 'u-p3'); });

  // Horario por bloques sin choques de docentes (CU-11)
  const pri = ['m1', 'm2', 'm3'], sec = ['m4', 'm5', 'm6', 'm7'];
  for (let d = 1; d <= 5; d++) {
    S.bloques.forEach((b, bi) => {
      S.horario.push({ id: `h-pa1-${d}-${b.id}`, paraleloId: 'pa1', dia: d, bloqueId: b.id, materiaId: pri[(d + bi) % 3] });
      S.horario.push({ id: `h-pa2-${d}-${b.id}`, paraleloId: 'pa2', dia: d, bloqueId: b.id, materiaId: sec[(d + bi) % 4] });
      S.horario.push({ id: `h-pa3-${d}-${b.id}`, paraleloId: 'pa3', dia: d, bloqueId: b.id, materiaId: sec[(d + bi + 2) % 4] });
    });
  }

  // Alumnos (CU-12)
  [
    ['a01', 'Sofía Gutiérrez', 'pa1'], ['a02', 'Mateo Flores', 'pa1'], ['a03', 'Valentina Mamani', 'pa1'], ['a04', 'Santiago Rojas', 'pa1'], ['a05', 'Camila Huanca', 'pa1'],
    ['a06', 'Diego Gutiérrez', 'pa2'], ['a07', 'Lucía López', 'pa2'], ['a08', 'Joaquín Ríos', 'pa2'], ['a09', 'Isabella Condori', 'pa2'], ['a10', 'Tomás Aguilar', 'pa2'], ['a11', 'Renata Paz', 'pa2'],
    ['a12', 'Emilia Cruz', 'pa3'], ['a13', 'Nicolás Ortiz', 'pa3'], ['a14', 'Martina Vega', 'pa3'], ['a15', 'Sebastián Arce', 'pa3'], ['a16', 'Antonella Ramos', 'pa3'],
  ].forEach(([id, nombre, paraleloId], i) => S.alumnos.push({ id, codigo: `EST-${String(i + 1).padStart(3, '0')}`, nombre, paraleloId, activo: true, historial: [] }));

  // Tutores y vínculos (CU-13). Las cuentas nuevas quedan pendientes de activación (CU-06).
  const tut = [
    ['t01', '4567890', 'Roberto Gutiérrez', 'roberto.gutierrez@correo.test', '70011223', [['a01', 'Padre'], ['a06', 'Padre']], 'rgutierrez', '1234', 'activo'],
    ['t02', '5678901', 'María López', 'maria.lopez@correo.test', '70022334', [['a07', 'Madre']], 'mlopez', 'inicio123', 'pendiente'],
    ['t03', '4567891', 'Ana Gutiérrez', 'ana.gutierrez@correo.test', '70011224', [['a01', 'Madre'], ['a06', 'Madre']], '4567891', 'ini7891', 'pendiente'],
  ];
  [['a02', 'Carmen', 'Madre'], ['a03', 'Raúl', 'Padre'], ['a04', 'Rosa', 'Madre'], ['a05', 'Javier', 'Padre'], ['a08', 'Silvia', 'Madre'],
   ['a09', 'Pedro', 'Padre'], ['a10', 'Gabriela', 'Madre'], ['a11', 'Fernando', 'Padre'], ['a12', 'Daniela', 'Madre'], ['a13', 'Ricardo', 'Padre'],
   ['a14', 'Mónica', 'Madre'], ['a15', 'Óscar', 'Padre'], ['a16', 'Verónica', 'Madre']].forEach(([aid, nom, par], i) => {
    const ap = alumno(aid).nombre.split(' ')[1];
    const doc = String(6100000 + i * 1373);
    tut.push([`t${String(i + 4).padStart(2, '0')}`, doc, `${nom} ${ap}`, quitarTildes(`${nom}.${ap}`).toLowerCase() + '@correo.test',
      '7' + String(1000000 + i * 4567).slice(0, 7), [[aid, par]], doc, 'ini' + doc.slice(-4), 'pendiente']);
  });
  tut.forEach(([id, documento, nombre, correo, celular, hijos, usuario, clave, estado]) => {
    const uid = 'u-' + id;
    S.usuarios.push({ id: uid, nombre, usuario, correo, rol: 'padre', clave, activo: true, estado });
    S.tutores.push({ id, nombre, documento, correo, celular, usuarioId: uid });
    hijos.forEach(([alumnoId, parentesco]) => S.vinculos.push({ tutorId: id, alumnoId, parentesco }));
  });

  // Celular registrado anteriormente por Roberto (CU-26)
  S.dispositivos.push({ id: 'd-seed', tutorId: 't01', nombre: 'Samsung A54 (registrado anteriormente)', token: 'push-8f2a91' });

  sembrarHistorial(base);
  return S;
}

/** Historial de los 3 días hábiles anteriores, para que el kardex y los avisos tengan contenido. */
function sembrarHistorial(base) {
  const d1 = sumarDiasHabiles(base, -1), d2 = sumarDiasHabiles(base, -2), d3 = sumarDiasHabiles(base, -3);
  const incid = {
    [d3]: { 'pa1|b2': { a01: 'F' }, 'pa2|b2': { a10: 'F' } },
    [d2]: { 'pa2|b3': { a06: 'A' }, 'pa3|b1': { a13: 'F' }, 'pa3|b4': { a15: 'A' } },
    [d1]: { 'pa2|b1': { a06: 'F' }, 'pa2|b3': { a09: 'A' }, 'pa1|b2': { a02: 'F' } },
  };
  [d3, d2, d1].forEach(f => {
    bloquesDelDia(f, null).forEach(h => {
      const marcas = {};
      alumnosDeParalelo(h.paraleloId).forEach(a => { marcas[a.id] = 'P'; });
      Object.assign(marcas, incid[f][`${h.paraleloId}|${h.bloqueId}`] || {});
      const b = bloque(h.bloqueId);
      const l = { id: nid('l'), fecha: f, horarioId: h.id, paraleloId: h.paraleloId, bloqueId: h.bloqueId, materiaId: h.materiaId, autorId: profesorDe(h.paraleloId, h.materiaId), hora: b.fin, marcas };
      S.listas.push(l);
      Object.entries(marcas).forEach(([aid, m]) => {
        if (m !== 'F' && m !== 'A') return;
        publicar(m === 'F' ? 'FaltaRegistrada' : 'AtrasoRegistrado',
          { alumnoId: aid, materiaId: l.materiaId, fecha: f, hora: b.fin, bloque: etiquetaBloque(l.bloqueId), ref: `${l.id}:${aid}`, listaId: l.id },
          { silencioso: true, fecha: f, hora: b.fin });
      });
    });
  });

  // Tarea no hecha de Diego el mismo día de su atraso: genera un resumen agrupado (CU-27)
  const t = { id: nid('tn'), fecha: d2, alumnoId: 'a06', paraleloId: 'pa2', materiaId: 'm6', profesorId: 'u-p3', descripcion: 'Informe de laboratorio: péndulo simple', anulado: null };
  S.tareas.push(t);
  publicar('TareaNoHechaRegistrada', { alumnoId: 'a06', materiaId: 'm6', fecha: d2, hora: '11:30', ref: t.id, tareaId: t.id, detalle: t.descripcion }, { silencioso: true, fecha: d2, hora: '11:30' });

  // Corrección hecha por el regente: falta convertida en licencia (CU-20 / CU-28)
  const lc = S.listas.find(l => l.fecha === d1 && l.paraleloId === 'pa1' && l.bloqueId === 'b2');
  if (lc) {
    S.correcciones.push({ id: nid('co'), listaId: lc.id, alumnoId: 'a02', de: 'F', a: 'L', motivo: 'Presentó certificado médico', autorId: 'u-reg', fecha: d1, hora: '12:10' });
    lc.marcas.a02 = 'L';
    publicar('AsistenciaCorregida', { alumnoId: 'a02', materiaId: lc.materiaId, fecha: d1, de: 'F', a: 'L', motivo: 'Presentó certificado médico', ref: `${lc.id}:a02`, listaId: lc.id, fechaAviso: d1, horaAviso: '12:10' }, { silencioso: true, fecha: d1, hora: '12:10' });
  }

  // Licencia vigente (CU-21)
  S.licencias.push({ id: nid('li'), alumnoId: 'a03', desde: base, hasta: sumarDiasHabiles(base, 1), motivo: 'Cita médica programada', respaldo: 'orden-medica.pdf', autorId: 'u-reg', fecha: d1 });

  // Comunicado con confirmación de lectura (CU-30 / CU-31 / CU-32)
  const destinatarios = resolverDestinatarios(['nivel:n2']);
  const com = {
    id: 'com-1', emisorId: 'u-reg', titulo: 'Feria de ciencias de Secundaria',
    texto: 'Estimadas familias:\n\nEl viernes realizaremos la feria de ciencias en el patio principal, de 9:00 a 12:00. Los estudiantes presentarán sus proyectos por curso.\n\nLes pedimos confirmar la lectura de este comunicado.',
    dest: ['nivel:n2'], destinoTexto: 'Secundaria', requiereConf: true, adjuntos: ['programa-feria.pdf'],
    estado: 'enviado', fecha: d3, hora: '08:00', destinatarios, lecturas: {},
  };
  destinatarios.slice(0, 6).forEach((d, i) => { com.lecturas[d.tutorId] = { abierto: `${d3} 1${i}:15`, confirmado: i < 4 ? `${d3} 1${i}:20` : null }; });
  S.comunicados.push(com);
  publicar('ComunicadoPublicado', { comunicadoId: com.id, titulo: com.titulo, fecha: d3, hora: '08:00' }, { silencioso: true, fecha: d3, hora: '08:00' });

  // Entrevista propuesta por la profesora de Matemática (CU-33)
  S.entrevistas.push({ id: 'ent-1', profesorId: 'u-p1', alumnoId: 'a06', tutorId: null, estado: 'propuesta', origen: 'profesor', fecha: sumarDiasHabiles(base, 2), hora: '15:00', lugar: 'Sala de profesores', motivo: 'Seguimiento del rendimiento en Matemática', preferencias: '', nota: null });
  publicar('EntrevistaPropuesta', { entrevistaId: 'ent-1', alumnoId: 'a06', fecha: d1, hora: '16:00' }, { silencioso: true, fecha: d1, hora: '16:00' });

  // Solicitud de reunión de Roberto a la profesora de primaria (CU-35)
  S.entrevistas.push({ id: 'ent-2', profesorId: 'u-p4', alumnoId: 'a01', tutorId: 't01', estado: 'solicitada', origen: 'tutor', fecha: null, hora: null, lugar: '', motivo: 'Conversar sobre la adaptación de Sofía al nuevo horario', preferencias: 'Martes o jueves por la tarde', nota: null });
  publicar('ReunionSolicitada', { entrevistaId: 'ent-2', alumnoId: 'a01', fecha: d1, hora: '18:30' }, { silencioso: true, fecha: d1, hora: '18:30' });

  // Los avisos anteriores a ayer ya fueron leídos
  S.avisos.forEach(a => { if (a.fecha < d1) a.leido = true; });
}
