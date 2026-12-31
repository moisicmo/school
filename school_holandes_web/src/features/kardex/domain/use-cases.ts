import type { PageQuery } from '@/core/domain/page'
import type { KardexFilters } from './entities'
import type { KardexRepository } from './repository'

export function createKardexUseCases(repository: KardexRepository) {
  return {
    find: (code: number, filters: KardexFilters, query: PageQuery) => repository.find(code, filters, query),
    requestExport: (code: number, filters: KardexFilters) => repository.requestExport(code, filters),
    exportStatus: (id: string) => repository.exportStatus(id),
  }
}

export type KardexUseCases = ReturnType<typeof createKardexUseCases>
