import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import { toPage, toPageParams, type PageDto } from '@/core/network/paged'
import type { ImportJob, ImportState, ImportType } from '../domain/entities'
import type { ImportRepository } from '../domain/repository'

interface ImportDto {
  id: string
  archivoNombre: string
  tipo: ImportType
  estado: ImportState
  filasNuevas: number
  filasActualizadas: number
  filasError: number
  motivoRechazo?: string | null
  iniciadaEn: string
}

const toImportJob = (dto: ImportDto): ImportJob => ({
  id: dto.id,
  fileName: dto.archivoNombre,
  type: dto.tipo,
  state: dto.estado,
  created: dto.filasNuevas,
  updated: dto.filasActualizadas,
  failed: dto.filasError,
  rejectionReason: dto.motivoRechazo,
  startedAt: dto.iniciadaEn,
})

export function createImportRepository(http: HttpClient): ImportRepository {
  return {
    list: async (query) => toPage(await http.get<PageDto<ImportDto>>(endpoints.imports, toPageParams(query)), toImportJob),
    async upload(type, file) {
      const form = new FormData()
      form.set('tipo', type)
      form.set('archivo', file)
      await http.post(endpoints.imports, form)
    },
    errors: async (id, query) =>
      toPage(await http.get<PageDto<{ fila: number; motivo: string }>>(`${endpoints.imports}/${id}/errores`, toPageParams(query)), (dto) => ({
        row: dto.fila,
        reason: dto.motivo,
      })),
    template: (type) => http.download(`${endpoints.imports}/plantillas/${type}`),
  }
}
