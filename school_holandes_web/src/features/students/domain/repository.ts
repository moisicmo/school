import type { Page, PageQuery } from '@/core/domain/page'
import type { CourseChange, NewStudent, Student, StudentProfile } from './entities'

export interface StudentQuery extends PageQuery {
  sectionId?: string
  state?: 'ACTIVO' | 'BAJA'
}

export interface StudentRepository {
  search(query: StudentQuery): Promise<Page<Student>>
  create(input: NewStudent): Promise<void>
  update(code: number, input: StudentProfile): Promise<void>
  changeCourse(code: number, change: CourseChange): Promise<void>
  withdraw(code: number, date: string, reason: string): Promise<void>
}
