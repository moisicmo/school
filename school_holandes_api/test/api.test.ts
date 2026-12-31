import assert from 'node:assert/strict'
import { after, before, test } from 'node:test'
import { loadConfig } from '../src/config.js'
import { createApp } from '../src/create-app.js'
import { Database } from '../src/database/database.js'

const config = loadConfig({
  JWT_SECRET: 'x'.repeat(32),
  ADMIN_USERNAME: 'admin',
  ADMIN_EMAIL: 'admin@colegio.test',
  ADMIN_PASSWORD: 'clave-de-prueba',
  DATABASE_URL: process.env.DATABASE_URL,
  MAX_SESSIONS: '2',
})

let app: Awaited<ReturnType<typeof createApp>>
let base: string
let admin: string
let parentId: string
let parentCredential: string
let parent: { tokenAcceso: string; tokenRenovacion: string }
let latestRefreshToken: string

const device = { plataforma: 'ANDROID', descripcion: 'prueba' }

async function call(method: string, path: string, { token, body }: { token?: string; body?: unknown } = {}) {
  const response = await fetch(`${base}${path}`, {
    method,
    headers: { 'Content-Type': 'application/json', ...(token && { Authorization: `Bearer ${token}` }) },
    body: body ? JSON.stringify(body) : undefined,
  })
  const text = await response.text()
  return { status: response.status, data: text ? JSON.parse(text) : undefined }
}

const login = (usuario: string, clave: string, extra = {}) => call('POST', '/auth/login', { body: { usuario, clave, dispositivo: device, ...extra } })

before(async () => {
  assert.ok(new URL(config.databaseUrl).pathname.endsWith('_test'))
  const database = new Database(config)
  await database.user.deleteMany()
  await database.$disconnect()
  app = await createApp(config, false)
  await app.listen(0, '127.0.0.1')
  base = `${await app.getUrl()}/api/v1`
})

after(() => app.close())

test('rechaza credenciales incorrectas y peticiones sin sesión', async () => {
  assert.equal((await login('admin', 'otra-clave')).status, 401)
  assert.equal((await login('nadie', 'otra-clave')).data.codigo, 'CREDENCIALES_INVALIDAS')
  assert.equal((await call('GET', '/usuarios')).status, 401)
  assert.equal((await call('POST', '/notificaciones/push', { body: { titulo: 'a', texto: 'b' } })).status, 401)
})

test('el administrativo crea un tutor con credencial inicial', async () => {
  admin = (await login('admin', 'clave-de-prueba')).data.tokenAcceso
  const created = await call('POST', '/tutores', {
    token: admin,
    body: { documentoIdentidad: '4567890', nombres: 'Roberto', apellidos: 'Gutiérrez', celular: '70000000', hijos: [{ codigo: 1001, parentesco: 'PADRE' }] },
  })
  assert.equal(created.status, 201)
  parentId = created.data.id
  parentCredential = created.data.credencialInicial
})

test('el tutor activa su cuenta antes de tener sesión', async () => {
  const pending = (await login('4567890', parentCredential)).data
  assert.equal(pending.requiereActivacion, true)
  assert.equal((await call('GET', '/mi/perfil', { token: pending.tokenAcceso })).status, 401)

  const activated = await call('POST', '/auth/activacion', {
    token: pending.tokenAcceso,
    body: { correo: 'tutor@colegio.test', celular: '70000000', claveNueva: 'clave-del-tutor', dispositivo: device },
  })
  assert.equal(activated.status, 200)
  parent = activated.data
})

test('un tutor no puede administrar ni enviar notificaciones', async () => {
  assert.equal((await call('GET', '/usuarios', { token: parent.tokenAcceso })).status, 403)
  assert.equal((await call('POST', '/notificaciones/push', { token: parent.tokenAcceso, body: { titulo: 'a', texto: 'b' } })).status, 403)
})

test('registra el celular y le envía la notificación', async () => {
  assert.equal((await call('POST', '/notificaciones/push', { token: admin, body: { titulo: 'a', texto: 'b' } })).data.codigo, 'SIN_DESTINATARIOS')
  const registration = { token: parent.tokenAcceso, body: { tokenPush: 'fcm:abc', plataforma: 'ANDROID' } }
  assert.equal((await call('POST', '/mi/dispositivos', registration)).status, 201)
  assert.equal((await call('POST', '/mi/dispositivos', registration)).status, 200)

  const sent = await call('POST', '/notificaciones/push', { token: admin, body: { titulo: 'Reunión', texto: 'Mañana', rol: 'PADRE' } })
  assert.deepEqual(sent.data, { enviados: 1, fallidos: 0, simulado: true })
})

test('la renovación rota el token y el límite de sesiones se respeta', async () => {
  const renewed = await call('POST', '/auth/renovar', { body: { tokenRenovacion: parent.tokenRenovacion } })
  assert.equal(renewed.status, 200)
  assert.equal((await call('POST', '/auth/renovar', { body: { tokenRenovacion: parent.tokenRenovacion } })).status, 401)

  await login('4567890', 'clave-del-tutor')
  const limited = await login('4567890', 'clave-del-tutor')
  assert.equal(limited.data.codigo, 'LIMITE_DISPOSITIVOS')
  const retried = await login('4567890', 'clave-del-tutor', { cerrarSesionId: limited.data.sesionesAbiertas[0].id })
  assert.equal(retried.status, 200)
  latestRefreshToken = retried.data.tokenRenovacion
})

test('cerrar sesión deja el celular sin notificaciones', async () => {
  const session = (await login('admin', 'clave-de-prueba')).data
  await call('POST', '/mi/dispositivos', { token: session.tokenAcceso, body: { tokenPush: 'fcm:xyz', plataforma: 'ANDROID' } })
  assert.equal((await call('POST', '/auth/logout', { token: session.tokenAcceso })).status, 204)
  assert.equal((await call('GET', '/mi/perfil', { token: session.tokenAcceso })).status, 401)
  const { data } = await call('GET', '/notificaciones/destinatarios', { token: admin })
  assert.ok(data.usuarios.every((user: { id: string }) => user.id === parentId))
})

test('el usuario y el correo no distinguen mayúsculas y los identificadores inválidos no fallan', async () => {
  const token = (await login('ADMIN', 'clave-de-prueba')).data.tokenAcceso
  const body = { nombreCompleto: 'Marta Paz', nombreUsuario: 'MPaz', correo: 'MPaz@Colegio.test', roles: ['DIRECCION'] }
  assert.equal((await call('POST', '/usuarios', { token, body })).status, 201)
  assert.equal((await call('POST', '/usuarios', { token, body: { ...body, nombreUsuario: 'mpaz', correo: 'otra@colegio.test' } })).status, 409)
  assert.equal((await call('POST', '/usuarios/no-es-un-id/activar', { token })).status, 404)
})

test('dos renovaciones simultáneas con el mismo token solo renuevan una vez', async () => {
  const attempts = await Promise.all([1, 2].map(() => call('POST', '/auth/renovar', { body: { tokenRenovacion: latestRefreshToken } })))
  assert.deepEqual(attempts.map((item) => item.status).sort(), [200, 401])
})
