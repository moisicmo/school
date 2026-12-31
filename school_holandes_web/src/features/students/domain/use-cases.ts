import type { CourseChange, NewStudent, StudentProfile } from './entities'
import type { StudentQuery, StudentRepository } from './repository'

export function createStudentUseCases(repository: StudentRepository) {
  return {
    search: (query: StudentQuery) => repository.search(query),
    create: (input: NewStudent) => repository.create(input),
    update: (code: number, input: StudentProfile) => repository.update(code, input),
    changeCourse: (code: number, change: CourseChange) => repository.changeCourse(code, change),
    withdraw: (code: number, date: string, reason: string) => repository.withdraw(code, date, reason),
  }
}

export type StudentUseCases = ReturnType<typeof createStudentUseCases>
