import { db } from '../db'
import { conflict, find, newId, route, rule } from '../http'
import type { YearRow } from '../seed'

interface NamedBody {
  nombre: string
  orden: number
}

const same = (a: string, b: string) => a.trim().toLowerCase() === b.trim().toLowerCase()

const activeStudents = (sectionId: string) =>
  db().students.filter((item) => item.estado === 'ACTIVO' && item.matriculas.some((entry) => entry.paraleloId === sectionId && !entry.fechaHasta)).length

export function sectionName(sectionId: string) {
  const section = db().sections.find((item) => item.id === sectionId)
  const course = db().courses.find((item) => item.id === section?.cursoId)
  return section && course ? `${course.nombre} ${section.nombre}` : ''
}

const toSection = (section: (ReturnType<typeof db>['sections'])[number]) => ({
  ...section,
  nombreCompleto: sectionName(section.id),
  alumnos: activeStudents(section.id),
})

function levelTree(gestionId: string | null) {
  return db().levels.map((level) => ({
    ...level,
    cursos: db()
      .courses.filter((course) => course.nivelId === level.id)
      .sort((a, b) => a.orden - b.orden)
      .map((course) => ({
        ...course,
        paralelos: db()
          .sections.filter((section) => section.cursoId === course.id && (!gestionId || section.gestionId === gestionId))
          .map(toSection),
      })),
  }))
}

const teacherOf = (sectionId: string, subjectId: string) =>
  db().assignments.find((item) => item.paraleloId === sectionId && item.materiaId === subjectId && !item.fechaHasta)?.profesorId

const teacherName = (id?: string) => db().users.find((item) => item.id === id)?.nombreCompleto ?? null

const isBusy = (teacherId: string, day: number, blockId: string, exceptSection: string) =>
  db().cells.some((cell) => cell.paraleloId !== exceptSection && cell.dia === day && cell.bloqueId === blockId && teacherOf(cell.paraleloId, cell.materiaId) === teacherId)

export const academicHandlers = [
  route('get', '/gestiones', () => db().years),
  route('get', '/gestiones/:id', ({ params }) => find(db().years, (item) => item.id === params.id)),
  route('post', '/gestiones', async ({ json }) => {
    const body = await json<Pick<YearRow, 'anio' | 'fechaInicio' | 'fechaFin'>>()
    if (db().years.some((item) => item.anio === body.anio)) throw conflict(`Ya existe la gestión ${body.anio}.`)
    const year: YearRow = { ...body, id: newId(), estado: 'BORRADOR', periodos: [] }
    db().years.push(year)
    return year
  }),
  route('put', '/gestiones/:id/periodos', async ({ params, json }) => {
    const year = find(db().years, (item) => item.id === params.id)
    const periods = await json<YearRow['periodos']>()
    periods.forEach((period, index) => {
      if (period.fechaFin < period.fechaInicio) throw rule(`${period.nombre}: la fecha de fin es anterior a la de inicio.`)
      if (period.fechaInicio < year.fechaInicio || period.fechaFin > year.fechaFin) throw rule(`${period.nombre} está fuera de las fechas de la gestión.`)
      if (index > 0 && period.fechaInicio <= periods[index - 1].fechaFin) throw rule(`${period.nombre} se superpone con el periodo anterior.`)
    })
    year.periodos = periods.map((period) => ({ ...period, id: newId() }))
    return year
  }),
  route('post', '/gestiones/:id/activar', ({ params }) => {
    const current = db().years.find((item) => item.estado === 'VIGENTE')
    if (current) throw conflict(`La gestión ${current.anio} sigue vigente. Ciérrala primero.`)
    const year = find(db().years, (item) => item.id === params.id)
    if (year.periodos.length === 0) throw rule('Define los periodos antes de activar la gestión.')
    year.estado = 'VIGENTE'
  }),
  route('post', '/gestiones/:id/cerrar', ({ params }) => {
    find(db().years, (item) => item.id === params.id).estado = 'CERRADA'
  }),

  route('get', '/niveles', ({ url }) => levelTree(url.searchParams.get('gestionId'))),
  route('post', '/niveles', async ({ json }) => {
    const body = await json<NamedBody>()
    if (db().levels.some((item) => same(item.nombre, body.nombre))) throw conflict('Ya existe un nivel con ese nombre.')
    const level = { ...body, id: newId() }
    db().levels.push(level)
    return level
  }),
  route('put', '/niveles/:id', async ({ params, json }) => {
    const body = await json<NamedBody>()
    if (db().levels.some((item) => item.id !== params.id && same(item.nombre, body.nombre))) throw conflict('Ya existe un nivel con ese nombre.')
    return Object.assign(find(db().levels, (item) => item.id === params.id), body)
  }),
  route('post', '/niveles/:id/cursos', async ({ params, json }) => {
    const body = await json<NamedBody>()
    if (db().courses.some((item) => item.nivelId === params.id && same(item.nombre, body.nombre))) throw conflict('Ya existe ese curso en el nivel.')
    const course = { ...body, id: newId(), nivelId: params.id }
    db().courses.push(course)
    return course
  }),
  route('put', '/cursos/:id', async ({ params, json }) => {
    const course = find(db().courses, (item) => item.id === params.id)
    const body = await json<NamedBody>()
    if (db().courses.some((item) => item.id !== course.id && item.nivelId === course.nivelId && same(item.nombre, body.nombre))) {
      throw conflict('Ya existe ese curso en el nivel.')
    }
    return Object.assign(course, body)
  }),
  route('get', '/paralelos', ({ url }) => {
    const gestionId = url.searchParams.get('gestionId')
    return db()
      .sections.filter((item) => !gestionId || item.gestionId === gestionId)
      .map(toSection)
      .sort((a, b) => a.nombreCompleto.localeCompare(b.nombreCompleto))
  }),
  route('post', '/cursos/:id/paralelos', async ({ params, json }) => {
    const body = await json<{ nombre: string; gestionId: string }>()
    if (db().sections.some((item) => item.cursoId === params.id && item.gestionId === body.gestionId && same(item.nombre, body.nombre))) {
      throw conflict(`El paralelo ${body.nombre} ya existe en este curso.`)
    }
    const section = { ...body, id: newId(), cursoId: params.id }
    db().sections.push(section)
    return toSection(section)
  }),
  route('delete', '/paralelos/:id', ({ params }) => {
    if (activeStudents(params.id) > 0) throw conflict('El paralelo tiene alumnos. Primero cámbialos de curso.')
    db().sections = db().sections.filter((item) => item.id !== params.id)
    db().cells = db().cells.filter((item) => item.paraleloId !== params.id)
    db().assignments = db().assignments.filter((item) => item.paraleloId !== params.id)
  }),

  route('get', '/materias', ({ url }) => {
    const levelId = url.searchParams.get('nivelId')
    return db().subjects.filter((item) => !levelId || item.nivelId === levelId)
  }),
  route('post', '/materias', async ({ json }) => {
    const body = await json<{ nivelId: string; nombre: string }>()
    if (db().subjects.some((item) => item.nivelId === body.nivelId && same(item.nombre, body.nombre))) throw conflict('Esa materia ya existe en el nivel.')
    const subject = { ...body, id: newId(), activa: true }
    db().subjects.push(subject)
    return subject
  }),
  route('put', '/materias/:id', async ({ params, json }) => {
    const body = await json<{ nivelId: string; nombre: string }>()
    if (db().subjects.some((item) => item.id !== params.id && item.nivelId === body.nivelId && same(item.nombre, body.nombre))) {
      throw conflict('Esa materia ya existe en el nivel.')
    }
    return Object.assign(find(db().subjects, (item) => item.id === params.id), body)
  }),
  route('delete', '/materias/:id', ({ params }) => {
    const subject = find(db().subjects, (item) => item.id === params.id)
    const isUsed = [...db().assignments, ...db().cells].some((item) => item.materiaId === subject.id)
    if (isUsed) {
      subject.activa = false
      return subject
    }
    db().subjects = db().subjects.filter((item) => item.id !== subject.id)
  }),

  route('get', '/asignaciones', ({ url }) => {
    const sectionId = url.searchParams.get('paraleloId')
    return db()
      .assignments.filter((item) => (!sectionId || item.paraleloId === sectionId) && (url.searchParams.get('vigentes') !== 'true' || !item.fechaHasta))
      .map((item) => ({ ...item, profesor: teacherName(item.profesorId) }))
  }),
  route('post', '/asignaciones', async ({ json }) => {
    const body = await json<{ paraleloId: string; materiaId: string; profesorId: string; fechaDesde: string }>()
    if (teacherOf(body.paraleloId, body.materiaId)) throw conflict('La materia ya tiene docente en este paralelo.')
    const clash = db().cells.some(
      (cell) => cell.paraleloId === body.paraleloId && cell.materiaId === body.materiaId && isBusy(body.profesorId, cell.dia, cell.bloqueId, body.paraleloId),
    )
    if (clash) throw rule('El docente ya tiene otra clase en uno de esos horarios.')
    const assignment = { ...body, id: newId(), fechaHasta: null }
    db().assignments.push(assignment)
    return assignment
  }),
  route('post', '/asignaciones/:id/cerrar', async ({ params, json }) => {
    const { fechaHasta } = await json<{ fechaHasta: string }>()
    find(db().assignments, (item) => item.id === params.id).fechaHasta = fechaHasta
  }),

  route('get', '/bloques-horario', () => db().blocks),
  route('put', '/bloques-horario', async ({ json }) => {
    const blocks = await json<{ id?: string; orden: number; horaInicio: string; horaFin: string }[]>()
    const overlaps = blocks.some((block, index) => index > 0 && block.horaInicio < blocks[index - 1].horaFin)
    if (overlaps) throw rule('Los bloques horarios se superponen.')
    db().blocks = blocks.map((block) => ({ ...block, id: block.id ?? newId() }))
    db().cells = db().cells.filter((cell) => db().blocks.some((block) => block.id === cell.bloqueId))
    return db().blocks
  }),
  route('get', '/paralelos/:id/horario', ({ params }) =>
    db()
      .cells.filter((cell) => cell.paraleloId === params.id)
      .map((cell) => ({
        horarioClaseId: cell.id,
        dia: cell.dia,
        bloque: db().blocks.find((block) => block.id === cell.bloqueId),
        materiaId: cell.materiaId,
        profesor: teacherName(teacherOf(cell.paraleloId, cell.materiaId)),
      })),
  ),
  route('put', '/paralelos/:id/horario/:dia/:bloqueId', async ({ params, json }) => {
    const { materiaId } = await json<{ materiaId: string }>()
    const teacherId = teacherOf(params.id, materiaId)
    const day = Number(params.dia)
    if (!teacherId) throw rule('La materia no tiene docente en este paralelo. Asígnalo primero.')
    if (isBusy(teacherId, day, params.bloqueId, params.id)) throw conflict(`Choque de horario: ${teacherName(teacherId)} ya tiene clase en ese bloque.`)
    db().cells = db().cells.filter((cell) => !(cell.paraleloId === params.id && cell.dia === day && cell.bloqueId === params.bloqueId))
    const cell = { id: newId(), paraleloId: params.id, dia: day, bloqueId: params.bloqueId, materiaId }
    db().cells.push(cell)
    return cell
  }),
  route('delete', '/paralelos/:id/horario/:dia/:bloqueId', ({ params }) => {
    db().cells = db().cells.filter((cell) => !(cell.paraleloId === params.id && cell.dia === Number(params.dia) && cell.bloqueId === params.bloqueId))
  }),
]
