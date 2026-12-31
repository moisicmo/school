import type { Role } from '@/features/auth/domain/entities'
import { routes } from './routes'

export const homeFor = (roles: Role[]) => (roles.includes('ADMINISTRATIVO') ? routes.panel : routes.kardex)
