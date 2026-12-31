export interface Assignment {
  id: string
  sectionId: string
  subjectId: string
  teacherId: string
  teacherName: string
  startDate: string
}

export interface AssignmentInput {
  sectionId: string
  subjectId: string
  teacherId: string
  startDate: string
}
