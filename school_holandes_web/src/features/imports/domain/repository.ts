import type { Page, PageQuery } from '@/core/domain/page'
import type { ImportJob, ImportRowError, ImportType } from './entities'

export interface ImportRepository {
  list(query: PageQuery): Promise<Page<ImportJob>>
  upload(type: ImportType, file: File): Promise<void>
  errors(id: string, query: PageQuery): Promise<Page<ImportRowError>>
  template(type: ImportType): Promise<Blob>
}
