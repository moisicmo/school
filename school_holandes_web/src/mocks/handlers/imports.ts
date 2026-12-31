import { HttpResponse } from 'msw'
import { db, persist } from '../db'
import { find, MockProblem, newId, paginate, route } from '../http'
import type { ImportRow } from '../seed'

const templates: Record<string, string[]> = {
  ESTRUCTURA: ['nivel', 'curso', 'paralelo'],
  HORARIO: ['curso', 'paralelo', 'dia', 'hora_inicio', 'materia', 'docente'],
  ALUMNOS: ['codigo', 'nombres', 'apellidos', 'curso', 'paralelo'],
  TUTORES: ['documento', 'nombres', 'apellidos', 'celular', 'codigo_alumno', 'parentesco'],
}

const processingTime = import.meta.env.MODE === 'test' ? 0 : 3000

function review(job: ImportRow, content: string) {
  const [header = '', ...rows] = content.replace(/^\uFEFF/, '').trim().split(/\r?\n/)
  const columns = header.split(/[;,]/).map((column) => column.trim().toLowerCase())
  const missing = templates[job.tipo].filter((column) => !columns.includes(column))
  if (missing.length > 0) {
    job.estado = 'RECHAZADA'
    job.motivoRechazo = `Faltan las columnas: ${missing.join(', ')}.`
    return
  }
  rows.forEach((row, index) => {
    const values = row.split(/[;,]/).map((value) => value.trim())
    if (values.length < columns.length || values.some((value) => !value)) job.errores.push({ fila: index + 2, motivo: 'Faltan datos en la fila.' })
    else job.filasNuevas += 1
  })
  job.filasError = job.errores.length
  job.estado = 'TERMINADA'
}

const toImport = ({ errores: _, ...job }: ImportRow) => job

export const importHandlers = [
  route('get', '/importaciones/plantillas/:tipo', ({ params }) => new HttpResponse(`${templates[params.tipo].join(',')}\n`, { headers: { 'Content-Type': 'text/csv' } })),
  route('get', '/importaciones', ({ url }) => paginate(db().imports.map(toImport), url)),
  route('post', '/importaciones', async ({ request }) => {
    const form = await request.formData()
    const file = form.get('archivo') as File
    const extension = file.name.split('.').pop()?.toLowerCase() ?? ''
    if (!['csv', 'xlsx', 'xls'].includes(extension)) throw new MockProblem(415, 'TIPO_ARCHIVO_NO_PERMITIDO', 'Usa un archivo .xlsx, .xls o .csv.')

    const job: ImportRow = {
      id: newId(),
      archivoNombre: file.name,
      tipo: String(form.get('tipo')),
      estado: 'EN_PROCESO',
      filasNuevas: 0,
      filasActualizadas: 0,
      filasError: 0,
      motivoRechazo: null,
      iniciadaEn: new Date().toISOString(),
      errores: [],
    }
    const content = extension === 'csv' ? await file.text() : `${templates[job.tipo].join(',')}\n`
    db().imports.unshift(job)
    setTimeout(() => {
      review(job, content)
      persist()
    }, processingTime)
    return HttpResponse.json({ id: job.id, estado: job.estado }, { status: 202 })
  }),
  route('get', '/importaciones/:id/errores', ({ params, url }) => paginate(find(db().imports, (item) => item.id === params.id).errores, url)),
]
