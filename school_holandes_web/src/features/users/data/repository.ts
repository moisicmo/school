import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import { toPage, toPageParams, type PageDto } from '@/core/network/paged'
import type { Role } from '@/features/auth/domain/entities'
import type { User } from '../domain/entities'
import type { UserRepository } from '../domain/repository'

interface UserDto {
  id: string
  nombreCompleto: string
  nombreUsuario: string
  correo: string
  roles: Role[]
  estado: 'PENDIENTE_ACTIVACION' | 'ACTIVO'
  activo: boolean
  ultimoIngreso?: string | null
}

type CredentialDto = { credencialInicial?: string } | undefined

const toCredential = (username: string, dto: CredentialDto) => (dto?.credencialInicial ? { username, password: dto.credencialInicial } : null)

function toUser(dto: UserDto): User {
  return {
    id: dto.id,
    fullName: dto.nombreCompleto,
    username: dto.nombreUsuario,
    email: dto.correo,
    roles: dto.roles,
    isPending: dto.estado === 'PENDIENTE_ACTIVACION',
    isActive: dto.activo,
    lastLoginAt: dto.ultimoIngreso,
  }
}

export function createUserRepository(http: HttpClient): UserRepository {
  return {
    async search({ role, active, ...query }) {
      const data = await http.get<PageDto<UserDto>>(endpoints.users, { ...toPageParams(query), rol: role, activo: active })
      return toPage(data, toUser)
    },
    async save(input, id) {
      const body = { nombreCompleto: input.fullName, nombreUsuario: input.username, correo: input.email, roles: [input.role] }
      if (id) {
        await http.put(`${endpoints.users}/${id}`, body)
        return null
      }
      return toCredential(input.username, await http.post<CredentialDto>(endpoints.users, body))
    },
    setActive: (id, active) => http.post(`${endpoints.users}/${id}/${active ? 'activar' : 'desactivar'}`),
    resetPassword: async (id, username) => toCredential(username, await http.post<CredentialDto>(`${endpoints.users}/${id}/restablecer-clave`)),
  }
}
