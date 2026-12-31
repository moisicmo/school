export interface UserRow {
  id: string
  nombreCompleto: string
  nombreUsuario: string
  correo: string
  roles: string[]
  estado: 'PENDIENTE_ACTIVACION' | 'ACTIVO'
  activo: boolean
  ultimoIngreso: string | null
  clave: string
  guardianId?: string
}

export interface SessionRow {
  id: string
  userId: string
  descripcion: string
  abiertaEn: string
  ultimoUsoEn: string
  accessToken: string
  refreshToken: string
}

export interface YearRow {
  id: string
  anio: number
  fechaInicio: string
  fechaFin: string
  estado: 'BORRADOR' | 'VIGENTE' | 'CERRADA'
  periodos: { id: string; nombre: string; orden: number; fechaInicio: string; fechaFin: string }[]
}

export interface EnrollmentRow {
  paraleloId: string
  fechaDesde: string
  fechaHasta: string | null
  motivoCambio: string | null
}

export interface StudentRow {
  codigo: number
  nombres: string
  apellidos: string
  documentoIdentidad: string | null
  fechaNacimiento: string | null
  estado: 'ACTIVO' | 'BAJA'
  fechaBaja: string | null
  motivoBaja: string | null
  matriculas: EnrollmentRow[]
}

export interface GuardianRow {
  id: string
  documentoIdentidad: string
  nombres: string
  apellidos: string
  correo: string | null
  celular: string
  estadoCuenta: 'PENDIENTE_ACTIVACION' | 'ACTIVO' | 'INACTIVO'
  hijos: { codigo: number; parentesco: string }[]
}

export interface ImportRow {
  id: string
  archivoNombre: string
  tipo: string
  estado: 'EN_PROCESO' | 'TERMINADA' | 'RECHAZADA'
  filasNuevas: number
  filasActualizadas: number
  filasError: number
  motivoRechazo: string | null
  iniciadaEn: string
  errores: { fila: number; motivo: string }[]
}

export interface DeletionRow {
  id: string
  guardianId: string
  motivo: string | null
  estado: 'PENDIENTE' | 'APROBADA' | 'RECHAZADA' | 'CANCELADA'
  solicitadaEn: string
  resueltaEn: string | null
  motivoRechazo: string | null
}

export interface IncidentRow {
  codigo: number
  fecha: string
  horaInicio: string | null
  tipoOriginal: string
  tipoActual: string
  estado: 'VIGENTE' | 'CORREGIDA' | 'ANULADA'
  materiaId: string | null
  descripcion: string | null
  registradaPor: string
  cambios: { tipoNuevo: string | null; motivo: string; realizadoPor: string; realizadoEn: string }[]
}

export interface Database {
  users: UserRow[]
  sessions: SessionRow[]
  school: { nombre: string; membrete: string; horaLimiteLicencia: string; maxSesionesPorUsuario: number; logo: string | null }
  link: { url: string; texto: string } | null
  years: YearRow[]
  levels: { id: string; nombre: string; orden: number }[]
  courses: { id: string; nivelId: string; nombre: string; orden: number }[]
  sections: { id: string; cursoId: string; gestionId: string; nombre: string }[]
  subjects: { id: string; nivelId: string; nombre: string; activa: boolean }[]
  assignments: { id: string; paraleloId: string; materiaId: string; profesorId: string; fechaDesde: string; fechaHasta: string | null }[]
  blocks: { id: string; orden: number; horaInicio: string; horaFin: string }[]
  cells: { id: string; paraleloId: string; dia: number; bloqueId: string; materiaId: string }[]
  students: StudentRow[]
  guardians: GuardianRow[]
  imports: ImportRow[]
  deletions: DeletionRow[]
  incidents: IncidentRow[]
  exports: { id: string; estado: 'EN_PROCESO' | 'LISTA'; urlDescarga: string | null }[]
}

function user(id: string, nombreCompleto: string, nombreUsuario: string, rol: string, clave = 'Admin123'): UserRow {
  return {
    id,
    nombreCompleto,
    nombreUsuario,
    correo: `${nombreUsuario}@colegio.test`,
    roles: [rol],
    estado: 'ACTIVO',
    activo: true,
    ultimoIngreso: null,
    clave,
  }
}

function student(codigo: number, nombres: string, apellidos: string, paraleloId: string): StudentRow {
  return {
    codigo,
    nombres,
    apellidos,
    documentoIdentidad: null,
    fechaNacimiento: null,
    estado: 'ACTIVO',
    fechaBaja: null,
    motivoBaja: null,
    matriculas: [{ paraleloId, fechaDesde: '2027-02-01', fechaHasta: null, motivoCambio: null }],
  }
}

function incident(codigo: number, fecha: string, tipo: string, materiaId: string | null, extra: Partial<IncidentRow> = {}): IncidentRow {
  return {
    codigo,
    fecha,
    horaInicio: materiaId ? '08:00' : null,
    tipoOriginal: tipo,
    tipoActual: tipo,
    estado: 'VIGENTE',
    materiaId,
    descripcion: null,
    registradaPor: 'Ana Rojas',
    cambios: [],
    ...extra,
  }
}

export function createSeed(): Database {
  return {
    users: [
      user('u-admin', 'Carla Méndez', 'admin', 'ADMINISTRATIVO'),
      user('u-ana', 'Ana Rojas', 'arojas', 'PROFESOR'),
      user('u-luis', 'Luis Vargas', 'lvargas', 'PROFESOR'),
      user('u-regente', 'Jorge Salas', 'jsalas', 'REGENTE'),
      user('u-direccion', 'Marta Paz', 'mpaz', 'DIRECCION'),
      { ...user('u-tutor', 'Roberto Gutiérrez', '4567890', 'PADRE', 'Padre123'), guardianId: 't-1' },
    ],
    sessions: [],
    school: {
      nombre: 'Unidad Educativa Privada Boliviano Holandés',
      membrete: 'Santa Cruz, Bolivia',
      horaLimiteLicencia: '08:30',
      maxSesionesPorUsuario: 3,
      logo: null,
    },
    link: { url: 'https://example.com', texto: 'Página del colegio' },
    years: [
      {
        id: 'g-2027',
        anio: 2027,
        fechaInicio: '2027-02-01',
        fechaFin: '2027-12-03',
        estado: 'VIGENTE',
        periodos: [
          { id: 'p-1', nombre: 'Primer trimestre', orden: 1, fechaInicio: '2027-02-01', fechaFin: '2027-05-14' },
          { id: 'p-2', nombre: 'Segundo trimestre', orden: 2, fechaInicio: '2027-05-17', fechaFin: '2027-08-27' },
          { id: 'p-3', nombre: 'Tercer trimestre', orden: 3, fechaInicio: '2027-08-30', fechaFin: '2027-12-03' },
        ],
      },
    ],
    levels: [
      { id: 'n-primaria', nombre: 'Primaria', orden: 1 },
      { id: 'n-secundaria', nombre: 'Secundaria', orden: 2 },
    ],
    courses: [
      { id: 'c-6p', nivelId: 'n-primaria', nombre: '6.º de Primaria', orden: 1 },
      { id: 'c-1s', nivelId: 'n-secundaria', nombre: '1.º de Secundaria', orden: 1 },
    ],
    sections: [
      { id: 's-6pa', cursoId: 'c-6p', gestionId: 'g-2027', nombre: 'A' },
      { id: 's-1sa', cursoId: 'c-1s', gestionId: 'g-2027', nombre: 'A' },
      { id: 's-1sb', cursoId: 'c-1s', gestionId: 'g-2027', nombre: 'B' },
    ],
    subjects: [
      { id: 'm-len-p', nivelId: 'n-primaria', nombre: 'Lenguaje', activa: true },
      { id: 'm-mat', nivelId: 'n-secundaria', nombre: 'Matemática', activa: true },
      { id: 'm-his', nivelId: 'n-secundaria', nombre: 'Historia', activa: true },
    ],
    assignments: [{ id: 'a-1', paraleloId: 's-1sa', materiaId: 'm-mat', profesorId: 'u-ana', fechaDesde: '2027-02-01', fechaHasta: null }],
    blocks: [
      { id: 'b-1', orden: 1, horaInicio: '08:00', horaFin: '08:45' },
      { id: 'b-2', orden: 2, horaInicio: '08:45', horaFin: '09:30' },
      { id: 'b-3', orden: 3, horaInicio: '09:45', horaFin: '10:30' },
    ],
    cells: [{ id: 'h-1', paraleloId: 's-1sa', dia: 1, bloqueId: 'b-1', materiaId: 'm-mat' }],
    students: [
      student(1001, 'Ana', 'Gutiérrez', 's-1sa'),
      student(1002, 'Diego', 'Gutiérrez', 's-6pa'),
      student(1003, 'Sofía', 'Flores', 's-1sa'),
      student(1004, 'Mateo', 'Quiroga', 's-1sb'),
    ],
    guardians: [
      {
        id: 't-1',
        documentoIdentidad: '4567890',
        nombres: 'Roberto',
        apellidos: 'Gutiérrez',
        correo: null,
        celular: '70011223',
        estadoCuenta: 'ACTIVO',
        hijos: [
          { codigo: 1001, parentesco: 'PADRE' },
          { codigo: 1002, parentesco: 'PADRE' },
        ],
      },
    ],
    imports: [],
    deletions: [],
    exports: [],
    incidents: [
      incident(1001, '2027-03-15', 'FALTA', 'm-mat'),
      incident(1001, '2027-03-22', 'ATRASO', 'm-his', { registradaPor: 'Luis Vargas' }),
      incident(1001, '2027-04-05', 'TAREA_NO_HECHA', 'm-mat', { descripcion: 'Ejercicios de la página 24' }),
      incident(1001, '2027-04-12', 'FALTA', 'm-mat', {
        tipoActual: 'PRESENTE',
        estado: 'CORREGIDA',
        cambios: [{ tipoNuevo: 'PRESENTE', motivo: 'Se marcó por error.', realizadoPor: 'Ana Rojas', realizadoEn: '2027-04-12T08:20:00-04:00' }],
      }),
      incident(1001, '2027-06-07', 'LICENCIA', null, { registradaPor: 'Jorge Salas' }),
      incident(1001, '2027-06-14', 'TAREA_NO_HECHA', 'm-his', {
        estado: 'ANULADA',
        registradaPor: 'Luis Vargas',
        cambios: [{ tipoNuevo: null, motivo: 'La tarea fue entregada.', realizadoPor: 'Luis Vargas', realizadoEn: '2027-06-15T10:00:00-04:00' }],
      }),
      incident(1002, '2027-03-18', 'FALTANTE_DIA', null, { registradaPor: 'Jorge Salas' }),
    ],
  }
}
