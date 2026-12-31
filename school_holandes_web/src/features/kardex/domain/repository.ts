import type { PageQuery } from '@/core/domain/page'
import type { Kardex, KardexExport, KardexFilters } from './entities'

export interface KardexRepository {
  find(code: number, filters: KardexFilters, query: PageQuery): Promise<Kardex>
  requestExport(code: number, filters: KardexFilters): Promise<KardexExport>
  exportStatus(id: string): Promise<KardexExport>
}
