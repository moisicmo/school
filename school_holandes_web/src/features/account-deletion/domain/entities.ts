export interface DeletionChild {
  code: number
  fullName: string
  otherActiveGuardians: number
}

export interface DeletionRequest {
  id: string
  guardianName: string
  documentId: string
  reason?: string | null
  requestedAt: string
  children: DeletionChild[]
}

export interface DeletionSubmission {
  username: string
  password: string
  reason: string
}
