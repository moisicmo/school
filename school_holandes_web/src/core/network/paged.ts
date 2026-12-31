import { pagination } from '@/core/constants/api'
import type { Page, PageQuery } from '@/core/domain/page'

export interface PageDto<T> {
  contenido: T[]
  pagina: number
  total: number
  totalPaginas: number
}

export function toPageParams({ page, size = pagination.pageSize, search }: PageQuery) {
  return { pagina: page, tamanio: size, buscar: search }
}

export function toPage<Dto, T>(dto: PageDto<Dto>, map: (item: Dto) => T): Page<T> {
  return {
    items: dto.contenido.map(map),
    page: dto.pagina,
    total: dto.total,
    totalPages: dto.totalPaginas,
  }
}
