export const endpoints = {
  authPrefix: '/auth/',
  login: '/auth/login',
  logout: '/auth/logout',
  refresh: '/auth/renovar',
  activation: '/auth/activacion',
  recovery: '/auth/recuperacion',
  recoveryConfirm: '/auth/recuperacion/confirmar',
  profile: '/mi/perfil',
  password: '/mi/clave',
  users: '/usuarios',
  school: '/colegio',
  schoolLogo: '/colegio/logo',
  externalLink: '/enlace-externo',
  academicYears: '/gestiones',
  levels: '/niveles',
  courses: '/cursos',
  sections: '/paralelos',
  subjects: '/materias',
  assignments: '/asignaciones',
  timeBlocks: '/bloques-horario',
  students: '/alumnos',
  guardians: '/tutores',
  imports: '/importaciones',
  kardex: '/kardex',
  myDeletionRequest: '/mi/solicitud-baja',
  deletionRequests: '/solicitudes-baja',
  push: '/notificaciones/push',
  pushRecipients: '/notificaciones/destinatarios',
} as const

export const pagination = {
  firstPage: 0,
  pageSize: 10,
  maxPageSize: 100,
} as const

export const httpStatus = {
  noContent: 204,
  unauthorized: 401,
  forbidden: 403,
  conflict: 409,
} as const

export const apiErrorCodes = {
  deviceLimit: 'LIMITE_DISPOSITIVOS',
  forbidden: 'SIN_PERMISO',
  network: 'SIN_CONEXION',
} as const
