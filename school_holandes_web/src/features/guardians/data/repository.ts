import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import { toPage, toPageParams, type PageDto } from '@/core/network/paged'
import type { AccountState, Guardian, GuardianProfile, Relationship } from '../domain/entities'
import type { GuardianRepository } from '../domain/repository'

interface GuardianDto {
  id: string
  documentoIdentidad: string
  nombres: string
  apellidos: string
  correo?: string | null
  celular: string
  estadoCuenta: AccountState
  hijos?: { codigo: number; nombreCompleto: string; parentesco: Relationship }[]
}

const toGuardian = (dto: GuardianDto): Guardian => ({
  id: dto.id,
  documentId: dto.documentoIdentidad,
  firstNames: dto.nombres,
  lastNames: dto.apellidos,
  email: dto.correo,
  phone: dto.celular,
  accountState: dto.estadoCuenta,
  children: (dto.hijos ?? []).map((child) => ({ code: child.codigo, fullName: child.nombreCompleto, relationship: child.parentesco })),
})

const toProfileBody = (input: GuardianProfile) => ({
  nombres: input.firstNames,
  apellidos: input.lastNames,
  correo: input.email || null,
  celular: input.phone,
})

export function createGuardianRepository(http: HttpClient): GuardianRepository {
  const childPath = (id: string, code: number) => `${endpoints.guardians}/${id}/alumnos/${code}`

  return {
    async search(query) {
      return toPage(await http.get<PageDto<GuardianDto>>(endpoints.guardians, toPageParams(query)), toGuardian)
    },
    async create(input) {
      const created = await http.post<GuardianDto & { credencialInicial: string }>(endpoints.guardians, {
        ...toProfileBody(input),
        documentoIdentidad: input.documentId,
        hijos: [{ codigo: input.studentCode, parentesco: input.relationship }],
      })
      return { username: created.documentoIdentidad, password: created.credencialInicial }
    },
    update: (id, input) => http.put(`${endpoints.guardians}/${id}`, toProfileBody(input)),
    link: (id, code, parentesco) => http.put(childPath(id, code), { parentesco }),
    unlink: (id, code) => http.delete(childPath(id, code)),
  }
}
