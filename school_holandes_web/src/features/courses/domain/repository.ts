import type { Level, NamedInput, Section } from './entities'

export interface CourseRepository {
  levels(academicYearId?: string): Promise<Level[]>
  sections(academicYearId?: string): Promise<Section[]>
  saveLevel(input: NamedInput, id?: string): Promise<void>
  createCourse(levelId: string, input: NamedInput): Promise<void>
  updateCourse(id: string, input: NamedInput): Promise<void>
  createSection(courseId: string, academicYearId: string, name: string): Promise<void>
  deleteSection(id: string): Promise<void>
}
