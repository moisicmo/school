import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import type { Course, Level, NamedInput, Section } from '../domain/entities'
import type { CourseRepository } from '../domain/repository'

interface SectionDto {
  id: string
  cursoId: string
  gestionId: string
  nombre: string
  nombreCompleto: string
  alumnos: number
}

interface CourseDto {
  id: string
  nivelId: string
  nombre: string
  orden: number
  paralelos?: SectionDto[]
}

interface LevelDto {
  id: string
  nombre: string
  orden: number
  cursos?: CourseDto[]
}

const toSection = (dto: SectionDto): Section => ({ id: dto.id, courseId: dto.cursoId, academicYearId: dto.gestionId, name: dto.nombre, fullName: dto.nombreCompleto, students: dto.alumnos })

const toCourse = (dto: CourseDto): Course => ({ id: dto.id, levelId: dto.nivelId, name: dto.nombre, order: dto.orden, sections: (dto.paralelos ?? []).map(toSection) })

const toLevel = (dto: LevelDto): Level => ({ id: dto.id, name: dto.nombre, order: dto.orden, courses: (dto.cursos ?? []).map(toCourse) })

const toBody = (input: NamedInput) => ({ nombre: input.name, orden: input.order })

export function createCourseRepository(http: HttpClient): CourseRepository {
  return {
    levels: async (gestionId) => (await http.get<LevelDto[]>(endpoints.levels, { gestionId })).map(toLevel),
    sections: async (gestionId) => (await http.get<SectionDto[]>(endpoints.sections, { gestionId })).map(toSection),
    async saveLevel(input, id) {
      await (id ? http.put(`${endpoints.levels}/${id}`, toBody(input)) : http.post(endpoints.levels, toBody(input)))
    },
    createCourse: (levelId, input) => http.post(`${endpoints.levels}/${levelId}/cursos`, toBody(input)),
    updateCourse: (id, input) => http.put(`${endpoints.courses}/${id}`, toBody(input)),
    createSection: (courseId, gestionId, nombre) => http.post(`${endpoints.courses}/${courseId}/paralelos`, { nombre, gestionId }),
    deleteSection: (id) => http.delete(`${endpoints.sections}/${id}`),
  }
}
