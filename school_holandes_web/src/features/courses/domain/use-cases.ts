import type { NamedInput } from './entities'
import type { CourseRepository } from './repository'

export function createCourseUseCases(repository: CourseRepository) {
  return {
    levels: async (academicYearId?: string) => (await repository.levels(academicYearId)).sort((a, b) => a.order - b.order),
    sections: (academicYearId?: string) => repository.sections(academicYearId),
    saveLevel: (input: NamedInput, id?: string) => repository.saveLevel(input, id),
    createCourse: (levelId: string, input: NamedInput) => repository.createCourse(levelId, input),
    updateCourse: (id: string, input: NamedInput) => repository.updateCourse(id, input),
    createSection: (courseId: string, academicYearId: string, name: string) => repository.createSection(courseId, academicYearId, name.toUpperCase()),
    deleteSection: (id: string) => repository.deleteSection(id),
  }
}

export type CourseUseCases = ReturnType<typeof createCourseUseCases>
