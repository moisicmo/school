import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import { toPage, toPageParams, type PageDto } from '@/core/network/paged'
import type { Enrollment, Student, StudentProfile } from '../domain/entities'
import type { StudentRepository } from '../domain/repository'

interface EnrollmentDto {
  paraleloId: string
  paralelo: string
  fechaDesde: string
  fechaHasta?: string | null
  motivoCambio?: string | null
}

interface StudentDto {
  codigo: number
  nombres: string
  apellidos: string
  documentoIdentidad?: string | null
  fechaNacimiento?: string | null
  estado: 'ACTIVO' | 'BAJA'
  fechaBaja?: string | null
  matriculaActual?: EnrollmentDto | null
  historialCursos?: EnrollmentDto[]
}

const toEnrollment = (dto: EnrollmentDto): Enrollment => ({
  sectionId: dto.paraleloId,
  sectionName: dto.paralelo,
  startDate: dto.fechaDesde,
  endDate: dto.fechaHasta,
  reason: dto.motivoCambio,
})

const toStudent = (dto: StudentDto): Student => ({
  code: dto.codigo,
  firstNames: dto.nombres,
  lastNames: dto.apellidos,
  documentId: dto.documentoIdentidad,
  birthDate: dto.fechaNacimiento,
  isActive: dto.estado === 'ACTIVO',
  withdrawnAt: dto.fechaBaja,
  enrollment: dto.matriculaActual ? toEnrollment(dto.matriculaActual) : null,
  history: (dto.historialCursos ?? []).map(toEnrollment),
})

const toProfileBody = (input: StudentProfile) => ({
  nombres: input.firstNames,
  apellidos: input.lastNames,
  documentoIdentidad: input.documentId || null,
  fechaNacimiento: input.birthDate || null,
})

export function createStudentRepository(http: HttpClient): StudentRepository {
  const path = (code: number) => `${endpoints.students}/${code}`

  return {
    async search({ sectionId, state, ...query }) {
      const data = await http.get<PageDto<StudentDto>>(endpoints.students, { ...toPageParams(query), paraleloId: sectionId, estado: state })
      return toPage(data, toStudent)
    },
    create: (input) => http.post(endpoints.students, { ...toProfileBody(input), codigo: input.code, paraleloId: input.sectionId, fechaDesde: input.startDate }),
    update: (code, input) => http.put(path(code), toProfileBody(input)),
    changeCourse: (code, change) =>
      http.post(`${path(code)}/cambio-curso`, { paraleloId: change.sectionId, fechaDesde: change.startDate, motivo: change.reason || null }),
    withdraw: (code, fecha, motivo) => http.post(`${path(code)}/baja`, { fecha, motivo }),
  }
}
