import { pagination } from '@/core/constants/api'
import type { UserInput } from './entities'
import type { UserQuery, UserRepository } from './repository'

export function createUserUseCases(repository: UserRepository) {
  return {
    search: (query: UserQuery) => repository.search(query),
    activeTeachers: async () => {
      const result = await repository.search({ page: pagination.firstPage, size: pagination.maxPageSize, role: 'PROFESOR', active: true })
      return result.items
    },
    save: (input: UserInput, id?: string) => repository.save(input, id),
    setActive: (id: string, active: boolean) => repository.setActive(id, active),
    resetPassword: (id: string, username: string) => repository.resetPassword(id, username),
  }
}

export type UserUseCases = ReturnType<typeof createUserUseCases>
