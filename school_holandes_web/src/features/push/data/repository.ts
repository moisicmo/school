import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import type { Role } from '@/features/auth/domain/entities'
import type { PushRepository } from '../domain/repository'

interface AudienceDto {
  simulado: boolean
  usuarios: { id: string; nombreCompleto: string; roles: Role[]; dispositivos: number }[]
}

interface ResultDto {
  enviados: number
  fallidos: number
  simulado: boolean
}

export function createPushRepository(http: HttpClient): PushRepository {
  return {
    async audience() {
      const dto = await http.get<AudienceDto>(endpoints.pushRecipients)
      return {
        isSimulated: dto.simulado,
        recipients: dto.usuarios.map((user) => ({ id: user.id, fullName: user.nombreCompleto, roles: user.roles, devices: user.dispositivos })),
      }
    },
    async send({ title, message, role, userId }) {
      const dto = await http.post<ResultDto>(endpoints.push, { titulo: title, texto: message, rol: role, usuarioId: userId })
      return { sent: dto.enviados, failed: dto.fallidos, isSimulated: dto.simulado }
    },
  }
}
