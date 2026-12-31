import { Navigate, Outlet } from 'react-router'
import type { Role } from '@/features/auth/domain/entities'
import { useSession } from '@/features/auth/presentation/session'
import { homeFor } from './home'

export function RequireRole({ role }: { role: Role }) {
  const { profile } = useSession()
  return profile.roles.includes(role) ? <Outlet /> : <Navigate to={homeFor(profile.roles)} replace />
}
