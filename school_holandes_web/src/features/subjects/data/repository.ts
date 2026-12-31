import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import type { Subject } from '../domain/entities'
import type { SubjectRepository } from '../domain/repository'

interface SubjectDto {
  id: string
  nivelId: string
  nombre: string
  activa: boolean
}

const toSubject = (dto: SubjectDto): Subject => ({ id: dto.id, levelId: dto.nivelId, name: dto.nombre, isActive: dto.activa })

export function createSubjectRepository(http: HttpClient): SubjectRepository {
  return {
    list: async (nivelId) => (await http.get<SubjectDto[]>(endpoints.subjects, { nivelId })).map(toSubject),
    async save(input, id) {
      const body = { nivelId: input.levelId, nombre: input.name }
      await (id ? http.put(`${endpoints.subjects}/${id}`, body) : http.post(endpoints.subjects, body))
    },
    remove: (id) => http.delete(`${endpoints.subjects}/${id}`),
  }
}
