export interface Section {
  id: string
  courseId: string
  academicYearId: string
  name: string
  fullName: string
  students: number
}

export interface Course {
  id: string
  levelId: string
  name: string
  order: number
  sections: Section[]
}

export interface Level {
  id: string
  name: string
  order: number
  courses: Course[]
}

export interface NamedInput {
  name: string
  order: number
}
