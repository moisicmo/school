import type { OpenSession, Profile, Role } from '../domain/entities'

export interface TokensDto {
  tokenAcceso: string
  tokenRenovacion?: string | null
  requiereActivacion?: boolean
}

export interface ProfileDto {
  id: string
  nombreCompleto: string
  nombreUsuario: string
  correo: string
  roles: Role[]
}

export interface OpenSessionDto {
  id: string
  descripcion: string
  ultimoUsoEn: string
}

export function toProfile(dto: ProfileDto): Profile {
  return { id: dto.id, fullName: dto.nombreCompleto, username: dto.nombreUsuario, email: dto.correo, roles: dto.roles }
}

export function toOpenSession(dto: OpenSessionDto): OpenSession {
  return { id: dto.id, description: dto.descripcion, lastUsedAt: dto.ultimoUsoEn }
}
