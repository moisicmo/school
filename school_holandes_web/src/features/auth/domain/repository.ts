import type { Activation, Credentials, Profile } from './entities'

export interface AuthRepository {
  hasSession(): boolean
  login(credentials: Credentials): Promise<{ requiresActivation: boolean }>
  activate(activation: Activation): Promise<void>
  logout(): Promise<void>
  discardSession(): void
  profile(): Promise<Profile>
  requestRecovery(email: string): Promise<void>
  confirmRecovery(token: string, newPassword: string): Promise<void>
  changePassword(currentPassword: string, newPassword: string): Promise<void>
}
