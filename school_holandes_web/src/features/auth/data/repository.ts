import { endpoints } from '@/core/constants/api'
import { strings } from '@/core/constants/strings'
import type { HttpClient } from '@/core/network/http-client'
import type { TokenStorage } from '@/core/storage/token-storage'
import type { AuthRepository } from '../domain/repository'
import { toProfile, type ProfileDto, type TokensDto } from './models'

export function createAuthRepository(http: HttpClient, tokens: TokenStorage): AuthRepository {
  return {
    hasSession: () => tokens.readAccessToken() !== null,
    async login({ username, password, closeSessionId }) {
      tokens.clear()
      const data = await http.post<TokensDto>(endpoints.login, {
        usuario: username,
        clave: password,
        dispositivo: { plataforma: 'WEB', descripcion: strings.auth.deviceDescription },
        cerrarSesionId: closeSessionId ?? null,
      })
      tokens.save({ accessToken: data.tokenAcceso, refreshToken: data.tokenRenovacion })
      return { requiresActivation: data.requiereActivacion ?? false }
    },
    async activate({ email, phone, password }) {
      const data = await http.post<TokensDto>(endpoints.activation, {
        correo: email,
        celular: phone,
        claveNueva: password,
        dispositivo: { plataforma: 'WEB', descripcion: strings.auth.deviceDescription },
      })
      tokens.save({ accessToken: data.tokenAcceso, refreshToken: data.tokenRenovacion })
    },
    async logout() {
      try {
        await http.post(endpoints.logout)
      } finally {
        tokens.clear()
      }
    },
    discardSession: () => tokens.clear(),
    profile: async () => toProfile(await http.get<ProfileDto>(endpoints.profile)),
    requestRecovery: (email) => http.post(endpoints.recovery, { correo: email }),
    confirmRecovery: (token, newPassword) => http.post(endpoints.recoveryConfirm, { token, claveNueva: newPassword }),
    changePassword: (currentPassword, newPassword) => http.put(endpoints.password, { claveActual: currentPassword, claveNueva: newPassword }),
  }
}
