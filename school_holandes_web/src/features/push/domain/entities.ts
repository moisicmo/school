import type { Role } from '@/features/auth/domain/entities'

export interface Recipient {
  id: string
  fullName: string
  roles: Role[]
  devices: number
}

export interface Audience {
  isSimulated: boolean
  recipients: Recipient[]
}

export interface PushInput {
  title: string
  message: string
  role?: Role
  userId?: string
}

export interface PushResult {
  sent: number
  failed: number
  isSimulated: boolean
}
