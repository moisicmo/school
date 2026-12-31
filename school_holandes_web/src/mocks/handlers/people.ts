import { db } from '../db'
import { conflict, find, matches, newId, paginate, route, rule } from '../http'
import type { GuardianRow, StudentRow } from '../seed'
import { sectionName } from './academic'

type StudentBody = Pick<StudentRow, 'nombres' | 'apellidos' | 'documentoIdentidad' | 'fechaNacimiento'>

type GuardianBody = Pick<GuardianRow, 'nombres' | 'apellidos' | 'correo' | 'celular'>

function toStudent({ matriculas, ...student }: StudentRow) {
  const history = matriculas.map((entry) => ({ ...entry, paralelo: sectionName(entry.paraleloId) }))
  return { ...student, matriculaActual: history.find((entry) => !entry.fechaHasta) ?? null, historialCursos: history }
}

const findStudent = (code: string | number) => find(db().students, (item) => item.codigo === Number(code))

const toGuardian = (guardian: GuardianRow) => ({
  ...guardian,
  hijos: guardian.hijos.map((child) => {
    const student = findStudent(child.codigo)
    return { ...child, nombreCompleto: `${student.nombres} ${student.apellidos}` }
  }),
})

export const peopleHandlers = [
  route('get', '/alumnos', ({ url }) => {
    const sectionId = url.searchParams.get('paraleloId')
    const state = url.searchParams.get('estado')
    const items = db()
      .students.filter((item) => !state || item.estado === state)
      .filter((item) => !sectionId || item.matriculas.some((entry) => entry.paraleloId === sectionId && !entry.fechaHasta))
      .filter((item) => matches(url.searchParams.get('buscar'), item.nombres, item.apellidos, item.codigo))
      .sort((a, b) => a.apellidos.localeCompare(b.apellidos) || a.nombres.localeCompare(b.nombres))
    return paginate(items.map(toStudent), url)
  }),
  route('post', '/alumnos', async ({ json }) => {
    const { codigo, paraleloId, fechaDesde, ...body } = await json<StudentBody & { codigo: number; paraleloId: string; fechaDesde: string }>()
    if (db().students.some((item) => item.codigo === codigo)) throw conflict(`Ya existe un alumno con el código ${codigo}.`)
    const student: StudentRow = {
      ...body,
      codigo,
      estado: 'ACTIVO',
      fechaBaja: null,
      motivoBaja: null,
      matriculas: [{ paraleloId, fechaDesde, fechaHasta: null, motivoCambio: null }],
    }
    db().students.push(student)
    return toStudent(student)
  }),
  route('put', '/alumnos/:codigo', async ({ params, json }) => toStudent(Object.assign(findStudent(params.codigo), await json<StudentBody>()))),
  route('post', '/alumnos/:codigo/cambio-curso', async ({ params, json }) => {
    const student = findStudent(params.codigo)
    const body = await json<{ paraleloId: string; fechaDesde: string; motivo: string | null }>()
    const current = student.matriculas.find((entry) => !entry.fechaHasta)
    if (current?.paraleloId === body.paraleloId) throw conflict('El alumno ya está en ese paralelo.')
    if (current && body.fechaDesde < current.fechaDesde) throw rule('La fecha es anterior a la inscripción actual.')
    if (current) current.fechaHasta = body.fechaDesde
    student.matriculas.push({ paraleloId: body.paraleloId, fechaDesde: body.fechaDesde, fechaHasta: null, motivoCambio: body.motivo })
    return toStudent(student)
  }),
  route('post', '/alumnos/:codigo/baja', async ({ params, json }) => {
    const { fecha, motivo } = await json<{ fecha: string; motivo: string }>()
    Object.assign(findStudent(params.codigo), { estado: 'BAJA', fechaBaja: fecha, motivoBaja: motivo })
  }),

  route('get', '/tutores', ({ url }) => {
    const items = db()
      .guardians.filter((item) => matches(url.searchParams.get('buscar'), item.nombres, item.apellidos, item.documentoIdentidad))
      .sort((a, b) => a.apellidos.localeCompare(b.apellidos))
    return paginate(items.map(toGuardian), url)
  }),
  route('post', '/tutores', async ({ json }) => {
    const body = await json<GuardianBody & { documentoIdentidad: string; hijos: GuardianRow['hijos'] }>()
    if (db().guardians.some((item) => item.documentoIdentidad === body.documentoIdentidad)) {
      throw conflict('Ya existe un tutor con ese documento. Vincula al hijo desde su fila.')
    }
    body.hijos.forEach((child) => findStudent(child.codigo))
    const guardian: GuardianRow = { ...body, id: newId(), estadoCuenta: 'PENDIENTE_ACTIVACION' }
    db().guardians.push(guardian)
    return { ...toGuardian(guardian), credencialInicial: newId().slice(0, 8) }
  }),
  route('put', '/tutores/:id', async ({ params, json }) => toGuardian(Object.assign(find(db().guardians, (item) => item.id === params.id), await json<GuardianBody>()))),
  route('put', '/tutores/:id/alumnos/:codigo', async ({ params, json }) => {
    const guardian = find(db().guardians, (item) => item.id === params.id)
    const { codigo } = findStudent(params.codigo)
    const { parentesco } = await json<{ parentesco: string }>()
    guardian.hijos = [...guardian.hijos.filter((child) => child.codigo !== codigo), { codigo, parentesco }]
  }),
  route('delete', '/tutores/:id/alumnos/:codigo', ({ params }) => {
    const guardian = find(db().guardians, (item) => item.id === params.id)
    guardian.hijos = guardian.hijos.filter((child) => child.codigo !== Number(params.codigo))
  }),
]
