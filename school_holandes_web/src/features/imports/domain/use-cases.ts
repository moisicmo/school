import type { PageQuery } from '@/core/domain/page'
import type { ImportType } from './entities'
import type { ImportRepository } from './repository'

export function createImportUseCases(repository: ImportRepository) {
  return {
    list: (query: PageQuery) => repository.list(query),
    upload: (type: ImportType, file: File) => repository.upload(type, file),
    errors: (id: string, query: PageQuery) => repository.errors(id, query),
    template: (type: ImportType) => repository.template(type),
  }
}

export type ImportUseCases = ReturnType<typeof createImportUseCases>
