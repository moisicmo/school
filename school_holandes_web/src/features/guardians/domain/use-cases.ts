import type { PageQuery } from '@/core/domain/page'
import type { GuardianProfile, NewGuardian, Relationship } from './entities'
import type { GuardianRepository } from './repository'

export function createGuardianUseCases(repository: GuardianRepository) {
  return {
    search: (query: PageQuery) => repository.search(query),
    create: (input: NewGuardian) => repository.create(input),
    update: (id: string, input: GuardianProfile) => repository.update(id, input),
    link: (id: string, studentCode: number, relationship: Relationship) => repository.link(id, studentCode, relationship),
    unlink: (id: string, studentCode: number) => repository.unlink(id, studentCode),
  }
}

export type GuardianUseCases = ReturnType<typeof createGuardianUseCases>
