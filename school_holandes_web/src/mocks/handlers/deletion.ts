import { db } from '../db'
import { conflict, find, newId, paginate, route, rule } from '../http'
import type { DeletionRow } from '../seed'

const activeGuardians = (code: number, exceptId: string) =>
  db().guardians.filter((item) => item.id !== exceptId && item.estadoCuenta === 'ACTIVO' && item.hijos.some((child) => child.codigo === code)).length

function toDetail(request: DeletionRow) {
  const guardian = find(db().guardians, (item) => item.id === request.guardianId)
  const { id, nombres, apellidos, documentoIdentidad } = guardian
  return {
    ...request,
    tutor: { id, nombres, apellidos, documentoIdentidad },
    hijos: guardian.hijos.map(({ codigo }) => {
      const student = find(db().students, (item) => item.codigo === codigo)
      return { codigo, nombreCompleto: `${student.nombres} ${student.apellidos}`, otrosTutoresActivos: activeGuardians(codigo, id) }
    }),
  }
}

const findPending = (id: string) => {
  const request = find(db().deletions, (item) => item.id === id)
  if (request.estado !== 'PENDIENTE') throw conflict('La solicitud ya fue atendida.')
  return request
}

export const deletionHandlers = [
  route('post', '/mi/solicitud-baja', async ({ user, json }) => {
    const { motivo, clave } = await json<{ motivo: string | null; clave: string }>()
    if (user.clave !== clave) throw rule('La contraseña actual no es correcta.')
    if (!user.guardianId) throw rule('Solo las cuentas de padres o tutores se eliminan desde aquí.')
    if (db().deletions.some((item) => item.guardianId === user.guardianId && item.estado === 'PENDIENTE')) {
      throw conflict('Ya tienes una solicitud pendiente.')
    }
    const request: DeletionRow = {
      id: newId(),
      guardianId: user.guardianId,
      motivo,
      estado: 'PENDIENTE',
      solicitadaEn: new Date().toISOString(),
      resueltaEn: null,
      motivoRechazo: null,
    }
    db().deletions.push(request)
    return request
  }),
  route('get', '/solicitudes-baja', ({ url }) => {
    const state = url.searchParams.get('estado') ?? 'PENDIENTE'
    return paginate(db().deletions.filter((item) => item.estado === state).map(toDetail), url)
  }),
  route('post', '/solicitudes-baja/:id/aprobar', async ({ params, json }) => {
    const request = findPending(params.id)
    const { confirmarHijosSinTutor } = await json<{ confirmarHijosSinTutor?: boolean }>()
    const orphans = toDetail(request).hijos.some((child) => child.otrosTutoresActivos === 0)
    if (orphans && !confirmarHijosSinTutor) throw rule('Un alumno quedaría sin tutores activos.')

    const owner = db().users.find((item) => item.guardianId === request.guardianId)
    db().sessions = db().sessions.filter((item) => item.userId !== owner?.id)
    db().users = db().users.filter((item) => item !== owner)
    db().guardians = db().guardians.filter((item) => item.id !== request.guardianId)
    db().deletions = db().deletions.filter((item) => item.guardianId !== request.guardianId)
  }),
  route('post', '/solicitudes-baja/:id/rechazar', async ({ params, json }) => {
    const request = findPending(params.id)
    const { motivo } = await json<{ motivo: string }>()
    Object.assign(request, { estado: 'RECHAZADA', motivoRechazo: motivo, resueltaEn: new Date().toISOString() })
  }),
]
