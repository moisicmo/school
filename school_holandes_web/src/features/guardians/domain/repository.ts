import type { Page, PageQuery } from '@/core/domain/page'
import type { Guardian, GuardianProfile, InitialCredential, NewGuardian, Relationship } from './entities'

export interface GuardianRepository {
  search(query: PageQuery): Promise<Page<Guardian>>
  create(input: NewGuardian): Promise<InitialCredential>
  update(id: string, input: GuardianProfile): Promise<void>
  link(id: string, studentCode: number, relationship: Relationship): Promise<void>
  unlink(id: string, studentCode: number): Promise<void>
}
