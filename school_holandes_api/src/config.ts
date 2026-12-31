export interface Config {
  jwtSecret: string
  databaseUrl: string
  maxSessions: number
  port: number
  host: string
  firebaseServiceAccount?: string
  admin: { username: string; email: string; password: string }
}

export const CONFIG = Symbol('CONFIG')

function required(env: NodeJS.ProcessEnv, name: string, minLength = 1) {
  const value = env[name] ?? ''
  if (value.length < minLength) throw new Error(`La variable ${name} es obligatoria (mínimo ${minLength} caracteres).`)
  return value
}

export function loadConfig(env: NodeJS.ProcessEnv = process.env): Config {
  return {
    jwtSecret: required(env, 'JWT_SECRET', 32),
    databaseUrl: required(env, 'DATABASE_URL'),
    maxSessions: Number(env.MAX_SESSIONS || 3),
    port: Number(env.PORT || 3000),
    host: env.HOST || '127.0.0.1',
    firebaseServiceAccount: env.FIREBASE_SERVICE_ACCOUNT || undefined,
    admin: {
      username: required(env, 'ADMIN_USERNAME'),
      email: required(env, 'ADMIN_EMAIL'),
      password: required(env, 'ADMIN_PASSWORD', 8),
    },
  }
}
