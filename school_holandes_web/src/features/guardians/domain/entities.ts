export type { InitialCredential } from '@/core/domain/credential'
export type Relationship = 'MADRE' | 'PADRE' | 'TUTOR' | 'ABUELO' | 'OTRO'

export type AccountState = 'PENDIENTE_ACTIVACION' | 'ACTIVO' | 'INACTIVO'

export interface Child {
  code: number
  fullName: string
  relationship: Relationship
}

export interface Guardian {
  id: string
  documentId: string
  firstNames: string
  lastNames: string
  email?: string | null
  phone: string
  accountState: AccountState
  children: Child[]
}

export interface GuardianProfile {
  firstNames: string
  lastNames: string
  email?: string
  phone: string
}

export interface NewGuardian extends GuardianProfile {
  documentId: string
  studentCode: number
  relationship: Relationship
}

