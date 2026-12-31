export interface Enrollment {
  sectionId: string
  sectionName: string
  startDate: string
  endDate?: string | null
  reason?: string | null
}

export interface Student {
  code: number
  firstNames: string
  lastNames: string
  documentId?: string | null
  birthDate?: string | null
  isActive: boolean
  withdrawnAt?: string | null
  enrollment?: Enrollment | null
  history: Enrollment[]
}

export interface StudentProfile {
  firstNames: string
  lastNames: string
  documentId?: string
  birthDate?: string
}

export interface NewStudent extends StudentProfile {
  code: number
  sectionId: string
  startDate: string
}

export interface CourseChange {
  sectionId: string
  startDate: string
  reason?: string
}
