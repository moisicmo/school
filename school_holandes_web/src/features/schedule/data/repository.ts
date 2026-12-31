import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import type { ScheduleRepository } from '../domain/repository'

interface TimeBlockDto {
  id?: string
  orden: number
  horaInicio: string
  horaFin: string
}

interface CellDto {
  dia: number
  bloque: TimeBlockDto
  materiaId: string
  profesor?: string | null
}

export function createScheduleRepository(http: HttpClient): ScheduleRepository {
  const cellPath = (sectionId: string, day: number, blockId: string) => `${endpoints.sections}/${sectionId}/horario/${day}/${blockId}`

  return {
    blocks: async () =>
      (await http.get<TimeBlockDto[]>(endpoints.timeBlocks)).map((dto) => ({ id: dto.id, order: dto.orden, start: dto.horaInicio, end: dto.horaFin })),
    saveBlocks: (blocks) =>
      http.put(
        endpoints.timeBlocks,
        blocks.map((block) => ({ id: block.id, orden: block.order, horaInicio: block.start, horaFin: block.end })),
      ),
    cells: async (sectionId) =>
      (await http.get<CellDto[]>(`${endpoints.sections}/${sectionId}/horario`)).map((dto) => ({
        day: dto.dia,
        blockId: dto.bloque.id ?? '',
        subjectId: dto.materiaId,
        teacherName: dto.profesor,
      })),
    setCell: (sectionId, day, blockId, materiaId) => http.put(cellPath(sectionId, day, blockId), { materiaId }),
    clearCell: (sectionId, day, blockId) => http.delete(cellPath(sectionId, day, blockId)),
  }
}
