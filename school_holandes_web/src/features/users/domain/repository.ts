import type { InitialCredential } from '@/core/domain/credential'
import type { Page, PageQuery } from '@/core/domain/page'
import type { Role } from '@/features/auth/domain/entities'
import type { User, UserInput } from './entities'

export interface UserQuery extends PageQuery {
  role?: Role
  active?: boolean
}

export interface UserRepository {
  search(query: UserQuery): Promise<Page<User>>
  save(input: UserInput, id?: string): Promise<InitialCredential | null>
  setActive(id: string, active: boolean): Promise<void>
  resetPassword(id: string, username: string): Promise<InitialCredential | null>
}
