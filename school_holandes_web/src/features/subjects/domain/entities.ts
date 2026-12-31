export interface Subject {
  id: string
  levelId: string
  name: string
  isActive: boolean
}

export type SubjectInput = Pick<Subject, 'levelId' | 'name'>
