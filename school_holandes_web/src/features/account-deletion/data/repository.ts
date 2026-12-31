import { endpoints } from '@/core/constants/api'
import { strings } from '@/core/constants/strings'
import type { HttpClient } from '@/core/network/http-client'
import { toPage, toPageParams, type PageDto } from '@/core/network/paged'
import type { TokenStorage } from '@/core/storage/token-storage'
import type { DeletionRequest } from '../domain/entities'
import type { DeletionRepository } from '../domain/repository'

interface DeletionDto {
  id: string
  motivo?: string | null
  solicitadaEn: string
  tutor: { nombres: string; apellidos: string; documentoIdentidad: string }
  hijos: { codigo: number; nombreCompleto: string; otrosTutoresActivos: number }[]
}

const toRequest = (dto: DeletionDto): DeletionRequest => ({
  id: dto.id,
  guardianName: `${dto.tutor.nombres} ${dto.tutor.apellidos}`,
  documentId: dto.tutor.documentoIdentidad,
  reason: dto.motivo,
  requestedAt: dto.solicitadaEn,
  children: dto.hijos.map((child) => ({ code: child.codigo, fullName: child.nombreCompleto, otherActiveGuardians: child.otrosTutoresActivos })),
})

export function createDeletionRepository(http: HttpClient, tokens: TokenStorage): DeletionRepository {
  return {
    async submit({ username, password, reason }) {
      tokens.clear()
      const session = await http.post<{ tokenAcceso: string }>(endpoints.login, {
        usuario: username,
        clave: password,
        dispositivo: { plataforma: 'WEB', descripcion: strings.legal.deleteAccount },
        cerrarSesionId: null,
      })
      tokens.save({ accessToken: session.tokenAcceso })
      try {
        await http.post(endpoints.myDeletionRequest, { motivo: reason || null, clave: password })
      } finally {
        await http.post(endpoints.logout).catch(() => undefined)
        tokens.clear()
      }
    },
    async pending(query) {
      const data = await http.get<PageDto<DeletionDto>>(endpoints.deletionRequests, { ...toPageParams(query), estado: 'PENDIENTE' })
      return toPage(data, toRequest)
    },
    approve: (id, confirmarHijosSinTutor) => http.post(`${endpoints.deletionRequests}/${id}/aprobar`, { confirmarHijosSinTutor }),
    reject: (id, motivo) => http.post(`${endpoints.deletionRequests}/${id}/rechazar`, { motivo }),
  }
}
