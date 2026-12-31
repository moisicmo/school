import { db } from '../db'
import { conflict, find, matches, MockProblem, newId, paginate, route, rule } from '../http'
import type { SessionRow, UserRow } from '../seed'

interface LoginBody {
  usuario: string
  clave: string
  dispositivo: { descripcion: string }
  cerrarSesionId: string | null
}

interface UserBody {
  nombreCompleto: string
  nombreUsuario: string
  correo: string
  roles: string[]
}

const toUser = ({ clave: _, ...user }: UserRow) => user

const toTokens = (session: SessionRow) => ({
  tokenAcceso: session.accessToken,
  tokenRenovacion: session.refreshToken,
  expiraEn: new Date(Date.now() + 15 * 60_000).toISOString(),
  sesionId: session.id,
  requiereActivacion: false,
})

function ensureUnique(body: UserBody, id?: string) {
  const others = db().users.filter((item) => item.id !== id)
  if (others.some((item) => item.correo.toLowerCase() === body.correo.toLowerCase())) throw conflict('Ya existe un usuario con ese correo.')
  if (others.some((item) => item.nombreUsuario.toLowerCase() === body.nombreUsuario.toLowerCase())) throw conflict('Ese nombre de usuario ya está en uso.')
}

export const identityHandlers = [
  route(
    'post',
    '/auth/login',
    async ({ json }) => {
      const body = await json<LoginBody>()
      const name = body.usuario.trim().toLowerCase()
      const user = db().users.find((item) => [item.nombreUsuario, item.correo].some((value) => value.toLowerCase() === name))
      if (!user || user.clave !== body.clave) throw new MockProblem(401, 'CREDENCIALES_INVALIDAS', 'Usuario o contraseña incorrectos.')
      if (!user.activo) throw new MockProblem(403, 'CUENTA_INACTIVA', 'La cuenta está desactivada.')

      db().sessions = db().sessions.filter((item) => item.id !== body.cerrarSesionId)
      const open = db().sessions.filter((item) => item.userId === user.id)
      if (open.length >= db().school.maxSesionesPorUsuario) {
        throw new MockProblem(409, 'LIMITE_DISPOSITIVOS', 'Ya tienes la sesión abierta en demasiados dispositivos.', {
          maximo: db().school.maxSesionesPorUsuario,
          sesionesAbiertas: open.map(({ id, descripcion, abiertaEn, ultimoUsoEn }) => ({ id, descripcion, abiertaEn, ultimoUsoEn, plataforma: 'WEB' })),
        })
      }

      const now = new Date().toISOString()
      const session = { id: newId(), userId: user.id, descripcion: body.dispositivo.descripcion, abiertaEn: now, ultimoUsoEn: now, accessToken: newId(), refreshToken: newId() }
      db().sessions.push(session)
      user.ultimoIngreso = now
      return { ...toTokens(session), usuario: toUser(user) }
    },
    { isPublic: true },
  ),
  route(
    'post',
    '/auth/renovar',
    async ({ json }) => {
      const { tokenRenovacion } = await json<{ tokenRenovacion: string }>()
      const session = db().sessions.find((item) => item.refreshToken === tokenRenovacion)
      if (!session) throw new MockProblem(401, 'SESION_CERRADA', 'La sesión fue cerrada.')
      Object.assign(session, { accessToken: newId(), refreshToken: newId(), ultimoUsoEn: new Date().toISOString() })
      return toTokens(session)
    },
    { isPublic: true },
  ),
  route('post', '/auth/logout', ({ request }) => {
    const token = request.headers.get('Authorization')?.replace('Bearer ', '')
    db().sessions = db().sessions.filter((item) => item.accessToken !== token)
  }),
  route('post', '/auth/recuperacion', () => new Response(null, { status: 202 }), { isPublic: true }),
  route('post', '/auth/recuperacion/confirmar', () => undefined, { isPublic: true }),
  route('get', '/mi/perfil', ({ user }) => toUser(user)),
  route('put', '/mi/clave', async ({ user, json }) => {
    const body = await json<{ claveActual: string; claveNueva: string }>()
    if (user.clave !== body.claveActual) throw new MockProblem(422, 'CLAVE_ACTUAL_INCORRECTA', 'La contraseña actual no es correcta.')
    user.clave = body.claveNueva
  }),

  route('get', '/usuarios', ({ url }) => {
    const role = url.searchParams.get('rol')
    const active = url.searchParams.get('activo')
    const items = db()
      .users.filter((item) => !item.roles.includes('PADRE'))
      .filter((item) => !role || item.roles.includes(role))
      .filter((item) => !active || String(item.activo) === active)
      .filter((item) => matches(url.searchParams.get('buscar'), item.nombreCompleto, item.nombreUsuario, item.correo))
    return paginate(items.map(toUser), url)
  }),
  route('post', '/usuarios', async ({ json }) => {
    const body = await json<UserBody>()
    ensureUnique(body)
    const user: UserRow = { ...body, id: newId(), estado: 'PENDIENTE_ACTIVACION', activo: true, ultimoIngreso: null, clave: newId() }
    db().users.push(user)
    return toUser(user)
  }),
  route('put', '/usuarios/:id', async ({ params, json }) => {
    const body = await json<UserBody>()
    const user = find(db().users, (item) => item.id === params.id)
    ensureUnique(body, user.id)
    return toUser(Object.assign(user, body))
  }),
  route('post', '/usuarios/:id/desactivar', ({ params, user }) => {
    if (params.id === user.id) throw rule('No puedes desactivar tu propia cuenta.')
    find(db().users, (item) => item.id === params.id).activo = false
    db().sessions = db().sessions.filter((item) => item.userId !== params.id)
  }),
  route('post', '/usuarios/:id/activar', ({ params }) => {
    find(db().users, (item) => item.id === params.id).activo = true
  }),
  route('post', '/usuarios/:id/restablecer-clave', ({ params }) => {
    find(db().users, (item) => item.id === params.id)
    return new Response(null, { status: 202 })
  }),
]
