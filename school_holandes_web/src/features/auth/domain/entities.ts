export type Role = 'PADRE' | 'PROFESOR' | 'REGENTE' | 'ADMINISTRATIVO' | 'DIRECCION'

export interface Profile {
  id: string
  fullName: string
  username: string
  email: string
  roles: Role[]
}

export interface Credentials {
  username: string
  password: string
  closeSessionId?: string
}

export interface OpenSession {
  id: string
  description: string
  lastUsedAt: string
}

export interface Activation {
  email: string
  phone: string
  password: string
}
