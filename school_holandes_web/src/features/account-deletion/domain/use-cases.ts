import type { PageQuery } from '@/core/domain/page'
import type { DeletionRequest, DeletionSubmission } from './entities'
import type { DeletionRepository } from './repository'

export const orphanedChildren = (request: DeletionRequest) => request.children.filter((child) => child.otherActiveGuardians === 0)

export function createDeletionUseCases(repository: DeletionRepository) {
  return {
    submit: (submission: DeletionSubmission) => repository.submit(submission),
    pending: (query: PageQuery) => repository.pending(query),
    approve: (request: DeletionRequest) => repository.approve(request.id, orphanedChildren(request).length > 0),
    reject: (id: string, reason: string) => repository.reject(id, reason),
  }
}

export type DeletionUseCases = ReturnType<typeof createDeletionUseCases>
