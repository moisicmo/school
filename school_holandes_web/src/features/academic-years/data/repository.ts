import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import type { AcademicYear, AcademicYearState } from '../domain/entities'
import type { AcademicYearRepository } from '../domain/repository'

interface AcademicYearDto {
  id: string
  anio: number
  fechaInicio: string
  fechaFin: string
  estado: AcademicYearState
  periodos?: { id: string; nombre: string; orden: number; fechaInicio: string; fechaFin: string }[]
}

function toAcademicYear(dto: AcademicYearDto): AcademicYear {
  return {
    id: dto.id,
    year: dto.anio,
    startDate: dto.fechaInicio,
    endDate: dto.fechaFin,
    state: dto.estado,
    periods: (dto.periodos ?? []).map((period) => ({ id: period.id, name: period.nombre, order: period.orden, startDate: period.fechaInicio, endDate: period.fechaFin })),
  }
}

export function createAcademicYearRepository(http: HttpClient): AcademicYearRepository {
  const path = (id: string) => `${endpoints.academicYears}/${id}`

  return {
    list: async () => (await http.get<AcademicYearDto[]>(endpoints.academicYears)).map(toAcademicYear),
    get: async (id) => toAcademicYear(await http.get<AcademicYearDto>(path(id))),
    create: (input) => http.post(endpoints.academicYears, { anio: input.year, fechaInicio: input.startDate, fechaFin: input.endDate }),
    savePeriods: (id, periods) =>
      http.put(
        `${path(id)}/periodos`,
        periods.map((period) => ({ nombre: period.name, orden: period.order, fechaInicio: period.startDate, fechaFin: period.endDate })),
      ),
    activate: (id) => http.post(`${path(id)}/activar`),
    close: (id) => http.post(`${path(id)}/cerrar`),
  }
}
