import { HttpResponse } from 'msw'
import { db, persist } from '../db'
import { find, newId, paginate, route } from '../http'
import { createPdf } from '../pdf'
import type { IncidentRow } from '../seed'
import { sectionName } from './academic'

interface Filters {
  periodoId?: string | null
  tipo: string[]
  materiaId?: string | null
  incluirAnuladas: boolean
}

const processingTime = import.meta.env.MODE === 'test' ? 0 : 1500

const roles = ['DIRECCION']

function select(code: number, filters: Filters) {
  const period = db()
    .years.flatMap((year) => year.periodos)
    .find((item) => item.id === filters.periodoId)

  return db()
    .incidents.filter((item) => item.codigo === code)
    .filter((item) => !period || (item.fecha >= period.fechaInicio && item.fecha <= period.fechaFin))
    .filter((item) => filters.tipo.length === 0 || filters.tipo.includes(item.tipoActual))
    .filter((item) => !filters.materiaId || item.materiaId === filters.materiaId)
    .filter((item) => filters.incluirAnuladas || item.estado !== 'ANULADA')
    .sort((a, b) => `${b.fecha}${b.horaInicio}`.localeCompare(`${a.fecha}${a.horaInicio}`))
}

function summarize(items: IncidentRow[]) {
  const totals: Record<string, number> = {}
  items
    .filter((item) => item.estado !== 'ANULADA' && item.tipoActual !== 'PRESENTE')
    .forEach((item) => {
      totals[item.tipoActual] = (totals[item.tipoActual] ?? 0) + 1
    })
  return totals
}

const subjectName = (id: string | null) => db().subjects.find((item) => item.id === id)?.nombre ?? null

function findStudent(code: number) {
  const { codigo, nombres, apellidos, matriculas } = find(db().students, (item) => item.codigo === code)
  return { codigo, nombres, apellidos, paralelo: sectionName(matriculas.find((entry) => !entry.fechaHasta)?.paraleloId ?? '') }
}

export const kardexHandlers = [
  route(
    'get',
    '/kardex/alumnos/:codigo',
    ({ params, url }) => {
      const student = findStudent(Number(params.codigo))
      const items = select(student.codigo, {
        periodoId: url.searchParams.get('periodoId'),
        tipo: url.searchParams.getAll('tipo'),
        materiaId: url.searchParams.get('materiaId'),
        incluirAnuladas: url.searchParams.get('incluirAnuladas') !== 'false',
      })
      const detail = paginate(items, url)
      return {
        alumno: student,
        totales: summarize(items),
        felicitaciones: 0,
        detalle: { ...detail, contenido: detail.contenido.map((item) => ({ ...item, materia: subjectName(item.materiaId) })) },
      }
    },
    { roles },
  ),
  route(
    'post',
    '/kardex/alumnos/:codigo/pdf',
    async ({ params, json }) => {
      const student = findStudent(Number(params.codigo))
      const filters = await json<Filters>()
      const items = select(student.codigo, { ...filters, incluirAnuladas: true })
      const job = { id: newId(), estado: 'EN_PROCESO' as 'EN_PROCESO' | 'LISTA', urlDescarga: null as string | null }
      db().exports.push(job)

      setTimeout(() => {
        job.estado = 'LISTA'
        job.urlDescarga = createPdf([
          db().school.nombre,
          db().school.membrete,
          '',
          `Kardex de ${student.nombres} ${student.apellidos}`,
          `${student.paralelo} · Código ${student.codigo}`,
          '',
          ...Object.entries(summarize(items)).map(([type, total]) => `${type}: ${total}`),
          '',
          ...items.map((item) => `${item.fecha}  ${item.tipoActual}  ${subjectName(item.materiaId) ?? ''}  ${item.estado}  ${item.registradaPor}`),
        ])
        persist()
      }, processingTime)

      return HttpResponse.json(job, { status: 202 })
    },
    { roles },
  ),
  route('get', '/kardex/exportaciones/:id', ({ params }) => find(db().exports, (item) => item.id === params.id), { roles }),
]
