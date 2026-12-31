import type { Subject, SubjectInput } from './entities'

export interface SubjectRepository {
  list(levelId?: string): Promise<Subject[]>
  save(input: SubjectInput, id?: string): Promise<void>
  remove(id: string): Promise<void>
}
