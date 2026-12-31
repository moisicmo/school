import { storageKeys } from '@/core/constants/storage-keys'

export interface Tokens {
  accessToken: string
  refreshToken?: string | null
}

export interface TokenStorage {
  readAccessToken(): string | null
  readRefreshToken(): string | null
  save(tokens: Tokens): void
  clear(): void
}

export function createTokenStorage(storage: Storage): TokenStorage {
  return {
    readAccessToken: () => storage.getItem(storageKeys.accessToken),
    readRefreshToken: () => storage.getItem(storageKeys.refreshToken),
    save: ({ accessToken, refreshToken }) => {
      storage.setItem(storageKeys.accessToken, accessToken)
      if (refreshToken) storage.setItem(storageKeys.refreshToken, refreshToken)
    },
    clear: () => {
      storage.removeItem(storageKeys.accessToken)
      storage.removeItem(storageKeys.refreshToken)
    },
  }
}
