import { createParamDecorator, ExecutionContext, SetMetadata } from '@nestjs/common'
import type { Role } from './roles.js'

export interface Session {
  userId: string
  sessionId: string
  roles: Role[]
}

export const IS_PUBLIC = 'isPublic'
export const ROLES = 'roles'

export const Public = () => SetMetadata(IS_PUBLIC, true)
export const Roles = (...allowed: Role[]) => SetMetadata(ROLES, allowed)
export const CurrentSession = createParamDecorator((_: unknown, context: ExecutionContext): Session => context.switchToHttp().getRequest().session)
