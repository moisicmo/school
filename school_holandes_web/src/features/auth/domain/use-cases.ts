import { strings } from '@/core/constants/strings'
import type { Activation, Credentials, Profile, Role } from './entities'
import type { AuthRepository } from './repository'

const panelRoles: Role[] = ['ADMINISTRATIVO', 'DIRECCION']

export function createAuthUseCases(repository: AuthRepository) {
  async function currentStaff(): Promise<Profile | null> {
    if (!repository.hasSession()) return null
    const profile = await repository.profile()
    if (profile.roles.some((role) => panelRoles.includes(role))) return profile
    await repository.logout()
    throw new Error(strings.errors.notAllowed)
  }

  return {
    currentStaff,
    async login(credentials: Credentials) {
      const { requiresActivation } = await repository.login(credentials)
      return requiresActivation ? { requiresActivation, profile: null } : { requiresActivation, profile: await currentStaff() }
    },
    async activate(activation: Activation) {
      await repository.activate(activation)
      return currentStaff()
    },
    logout: () => repository.logout(),
    discardSession: () => repository.discardSession(),
    requestRecovery: (email: string) => repository.requestRecovery(email),
    confirmRecovery: (token: string, newPassword: string) => repository.confirmRecovery(token, newPassword),
    changePassword: (currentPassword: string, newPassword: string) => repository.changePassword(currentPassword, newPassword),
  }
}

export type AuthUseCases = ReturnType<typeof createAuthUseCases>
