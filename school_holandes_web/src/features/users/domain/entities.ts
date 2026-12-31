import type { Role } from '@/features/auth/domain/entities'

export type StaffRole = Exclude<Role, 'PADRE'>

export interface User {
  id: string
  fullName: string
  username: string
  email: string
  roles: Role[]
  isPending: boolean
  isActive: boolean
  lastLoginAt?: string | null
}

export interface UserInput {
  fullName: string
  username: string
  email: string
  role: StaffRole
}
