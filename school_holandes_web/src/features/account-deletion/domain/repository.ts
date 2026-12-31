import type { Page, PageQuery } from '@/core/domain/page'
import type { DeletionRequest, DeletionSubmission } from './entities'

export interface DeletionRepository {
  submit(submission: DeletionSubmission): Promise<void>
  pending(query: PageQuery): Promise<Page<DeletionRequest>>
  approve(id: string, confirmOrphans: boolean): Promise<void>
  reject(id: string, reason: string): Promise<void>
}
