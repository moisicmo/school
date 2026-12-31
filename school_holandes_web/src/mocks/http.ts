import { delay, http, HttpResponse, type HttpHandler } from 'msw'
import { env } from '@/core/config/env'
import { db, persist } from './db'
import type { UserRow } from './seed'

export class MockProblem extends Error {
  readonly status: number
  readonly codigo: string
  readonly extra: Record<string, unknown>

  constructor(status: number, codigo: string, detail: string, extra: Record<string, unknown> = {}) {
    super(detail)
    this.status = status
    this.codigo = codigo
    this.extra = extra
  }
}

export const notFound = () => new MockProblem(404, 'NO_ENCONTRADO', 'El registro no existe.')
export const conflict = (detail: string) => new MockProblem(409, 'CONFLICTO', detail)
export const rule = (detail: string) => new MockProblem(422, 'REGLA_DE_NEGOCIO', detail)

export const newId = () => crypto.randomUUID()

export function find<T>(items: T[], predicate: (item: T) => boolean): T {
  const item = items.find(predicate)
  if (!item) throw notFound()
  return item
}

export function paginate<T>(items: T[], url: URL) {
  const pagina = Number(url.searchParams.get('pagina') ?? 0)
  const tamanio = Number(url.searchParams.get('tamanio') ?? 20)
  return {
    contenido: items.slice(pagina * tamanio, (pagina + 1) * tamanio),
    pagina,
    tamanio,
    total: items.length,
    totalPaginas: Math.ceil(items.length / tamanio),
  }
}

const normalize = (value: string) => value.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase()

export function matches(search: string | null, ...values: unknown[]) {
  return !search || normalize(values.join(' ')).includes(normalize(search))
}

interface Context {
  request: Request
  url: URL
  params: Record<string, string>
  user: UserRow
  json: <T>() => Promise<T>
}

type Method = 'get' | 'post' | 'put' | 'delete'

type Resolver = (context: Context) => unknown

const latency = import.meta.env.MODE === 'test' ? 0 : 150

function backendUser(token: string): UserRow {
  const payload = token.split('.')[1].replace(/-/g, '+').replace(/_/g, '/')
  const bytes = Uint8Array.from(atob(payload), (char) => char.charCodeAt(0))
  const claims = JSON.parse(new TextDecoder().decode(bytes)) as { sub: string; name: string; roles: string[] }
  return { id: claims.sub, nombreCompleto: claims.name, nombreUsuario: '', correo: '', roles: claims.roles, estado: 'ACTIVO', activo: true, ultimoIngreso: null, clave: '' }
}

function authenticate(request: Request) {
  const token = request.headers.get('Authorization')?.replace('Bearer ', '')
  if (env.realAuth && token) return backendUser(token)
  const session = db().sessions.find((item) => item.accessToken === token)
  const user = db().users.find((item) => item.id === session?.userId && item.activo)
  if (!user) throw new MockProblem(401, 'NO_AUTENTICADO', 'La sesión no es válida.')
  return user
}

function respond(result: unknown) {
  if (result instanceof Response) return result
  if (result === undefined) return new HttpResponse(null, { status: 204 })
  return HttpResponse.json(result as Record<string, unknown>)
}

const directorReads = ['/alumnos', '/paralelos', '/materias', '/gestiones/:id', '/colegio', '/enlace-externo']

function allowedRoles(method: Method, path: string) {
  return method === 'get' && directorReads.includes(path) ? ['ADMINISTRATIVO', 'DIRECCION'] : ['ADMINISTRATIVO']
}

interface RouteOptions {
  isPublic?: boolean
  roles?: string[]
}

export function route(method: Method, path: string, resolver: Resolver, { isPublic = false, roles = allowedRoles(method, path) }: RouteOptions = {}): HttpHandler {
  return http[method](`*${env.apiBaseUrl}${path}`, async ({ request, params }) => {
    await delay(latency)
    try {
      const user = isPublic ? (undefined as unknown as UserRow) : authenticate(request)
      if (!isPublic && !path.startsWith('/mi/') && !path.startsWith('/auth/') && !roles.some((role) => user.roles.includes(role))) {
        throw new MockProblem(403, 'SIN_PERMISO', 'No tienes permiso para esta acción.')
      }
      const result = await resolver({
        request,
        url: new URL(request.url),
        params: params as Record<string, string>,
        user,
        json: <T>() => request.json() as Promise<T>,
      })
      if (method !== 'get') persist()
      return respond(result)
    } catch (error) {
      if (!(error instanceof MockProblem)) throw error
      return HttpResponse.json({ status: error.status, codigo: error.codigo, title: error.message, detail: error.message, ...error.extra }, { status: error.status })
    }
  })
}
