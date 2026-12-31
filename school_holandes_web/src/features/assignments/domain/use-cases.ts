import type { AssignmentInput } from './entities'
import type { AssignmentRepository } from './repository'

export function createAssignmentUseCases(repository: AssignmentRepository) {
  return {
    current: (sectionId: string) => repository.current(sectionId),
    async assign(input: AssignmentInput, previousId?: string) {
      if (previousId) await repository.close(previousId, input.startDate)
      await repository.create(input)
    },
    close: (id: string, endDate: string) => repository.close(id, endDate),
  }
}

export type AssignmentUseCases = ReturnType<typeof createAssignmentUseCases>
