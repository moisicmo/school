import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import type { Assignment } from '../domain/entities'
import type { AssignmentRepository } from '../domain/repository'

interface AssignmentDto {
  id: string
  paraleloId: string
  materiaId: string
  profesorId: string
  profesor: string
  fechaDesde: string
}

const toAssignment = (dto: AssignmentDto): Assignment => ({
  id: dto.id,
  sectionId: dto.paraleloId,
  subjectId: dto.materiaId,
  teacherId: dto.profesorId,
  teacherName: dto.profesor,
  startDate: dto.fechaDesde,
})

export function createAssignmentRepository(http: HttpClient): AssignmentRepository {
  return {
    current: async (paraleloId) => (await http.get<AssignmentDto[]>(endpoints.assignments, { paraleloId, vigentes: true })).map(toAssignment),
    create: (input) =>
      http.post(endpoints.assignments, {
        paraleloId: input.sectionId,
        materiaId: input.subjectId,
        profesorId: input.teacherId,
        fechaDesde: input.startDate,
      }),
    close: (id, fechaHasta) => http.post(`${endpoints.assignments}/${id}/cerrar`, { fechaHasta }),
  }
}
