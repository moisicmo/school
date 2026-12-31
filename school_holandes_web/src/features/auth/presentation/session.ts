import { createContext, useContext } from 'react'
import type { Profile } from '../domain/entities'

export interface Session {
  profile: Profile
  logout: () => void
}

export const SessionContext = createContext<Session | null>(null)

export function useSession() {
  const session = useContext(SessionContext)
  if (!session) throw new Error('SessionContext')
  return session
}
