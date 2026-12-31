export const env = {
  realAuth: import.meta.env.VITE_REAL_AUTH === 'true',
  hasPushBackend: import.meta.env.VITE_API_MOCK !== 'true' || import.meta.env.VITE_REAL_AUTH === 'true',
  apiBaseUrl: import.meta.env.VITE_API_BASE_URL ?? '/api/v1',
  privacyEmail: import.meta.env.VITE_PRIVACY_EMAIL ?? '',
}
