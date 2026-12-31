import type { SubjectInput } from './entities'
import type { SubjectRepository } from './repository'

export function createSubjectUseCases(repository: SubjectRepository) {
  return {
    list: (levelId?: string) => repository.list(levelId),
    save: (input: SubjectInput, id?: string) => repository.save(input, id),
    remove: (id: string) => repository.remove(id),
  }
}

export type SubjectUseCases = ReturnType<typeof createSubjectUseCases>
