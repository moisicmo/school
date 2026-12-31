import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import { toPage, toPageParams, type PageDto } from '@/core/network/paged'
import type { Incident, IncidentState, IncidentType, KardexExport } from '../domain/entities'
import type { KardexRepository } from '../domain/repository'

interface IncidentDto {
  fecha: string
  horaInicio?: string | null
  tipoOriginal: IncidentType
  tipoActual: IncidentType
  estado: IncidentState
  materia?: string | null
  descripcion?: string | null
  registradaPor: string
  cambios?: { tipoNuevo?: IncidentType | null; motivo: string; realizadoPor: string; realizadoEn: string }[]
}

interface KardexDto {
  alumno: { codigo: number; nombres: string; apellidos: string; paralelo: string }
  totales: Partial<Record<IncidentType, number>>
  detalle: PageDto<IncidentDto>
}

interface ExportDto {
  id: string
  estado: KardexExport['state']
  urlDescarga?: string | null
}

const toIncident = (dto: IncidentDto): Incident => ({
  date: dto.fecha,
  time: dto.horaInicio,
  originalType: dto.tipoOriginal,
  currentType: dto.tipoActual,
  state: dto.estado,
  subject: dto.materia,
  description: dto.descripcion,
  author: dto.registradaPor,
  changes: (dto.cambios ?? []).map((change) => ({ newType: change.tipoNuevo, reason: change.motivo, author: change.realizadoPor, date: change.realizadoEn })),
})

const toExport = (dto: ExportDto): KardexExport => ({ id: dto.id, state: dto.estado, downloadUrl: dto.urlDescarga })

export function createKardexRepository(http: HttpClient): KardexRepository {
  const path = (code: number) => `${endpoints.kardex}/alumnos/${code}`

  return {
    async find(code, filters, query) {
      const dto = await http.get<KardexDto>(path(code), {
        ...toPageParams(query),
        periodoId: filters.periodId,
        tipo: filters.type,
        materiaId: filters.subjectId,
        incluirAnuladas: filters.includeVoided,
      })
      return {
        student: { code: dto.alumno.codigo, fullName: `${dto.alumno.nombres} ${dto.alumno.apellidos}`, section: dto.alumno.paralelo },
        totals: dto.totales,
        incidents: toPage(dto.detalle, toIncident),
      }
    },
    requestExport: async (code, filters) =>
      toExport(
        await http.post<ExportDto>(`${path(code)}/pdf`, {
          periodoId: filters.periodId ?? null,
          tipo: filters.type ? [filters.type] : [],
          materiaId: filters.subjectId ?? null,
        }),
      ),
    exportStatus: async (id) => toExport(await http.get<ExportDto>(`${endpoints.kardex}/exportaciones/${id}`)),
  }
}
