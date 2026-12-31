import { randomBytes } from 'node:crypto'
import { existsSync, writeFileSync } from 'node:fs'
import { userInfo } from 'node:os'

if (existsSync('.env')) {
  console.log('.env ya existe, no se modificó.')
  process.exit(0)
}

const database = `postgresql://${userInfo().username}@127.0.0.1:5432/`
const password = randomBytes(9).toString('base64url')

writeFileSync(
  '.env',
  [
    `JWT_SECRET=${randomBytes(48).toString('base64url')}`,
    'ADMIN_USERNAME=admin',
    'ADMIN_EMAIL=admin@colegio.test',
    `ADMIN_PASSWORD=${password}`,
    `DATABASE_URL=${database}school_holandes`,
    `TEST_DATABASE_URL=${database}school_holandes_test`,
    'MAX_SESSIONS=3',
    'PORT=3000',
    'HOST=127.0.0.1',
    'FIREBASE_SERVICE_ACCOUNT=',
    '',
  ].join('\n'),
  { mode: 0o600 },
)

console.log('.env creado. El usuario y la contraseña del primer administrativo están ahí.')
