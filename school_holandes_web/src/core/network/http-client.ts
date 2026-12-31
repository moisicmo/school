import { apiErrorCodes, endpoints, httpStatus } from '@/core/constants/api'
import { strings } from '@/core/constants/strings'
import { ApiError, type Problem } from '@/core/network/api-error'
import type { TokenStorage } from '@/core/storage/token-storage'

type QueryValue = string | number | boolean | undefined

interface RequestOptions {
  query?: Record<string, QueryValue>
  body?: unknown
}

export interface HttpClient {
  get<T>(path: string, query?: RequestOptions['query']): Promise<T>
  post<T = void>(path: string, body?: unknown): Promise<T>
  put<T = void>(path: string, body?: unknown): Promise<T>
  delete<T = void>(path: string): Promise<T>
  download(path: string): Promise<Blob>
}

interface Dependencies {
  baseUrl: string
  tokens: TokenStorage
  onSessionExpired: () => void
}

export function createHttpClient({ baseUrl, tokens, onSessionExpired }: Dependencies): HttpClient {
  let renewal: Promise<boolean> | null = null

  async function send(method: string, path: string, { query, body }: RequestOptions) {
    const url = new URL(`${baseUrl}${path}`, window.location.origin)
    Object.entries(query ?? {}).forEach(([key, value]) => {
      if (value !== undefined && value !== '') url.searchParams.set(key, String(value))
    })

    const headers = new Headers()
    const token = tokens.readAccessToken()
    if (token) headers.set('Authorization', `Bearer ${token}`)

    const isForm = body instanceof FormData
    if (body !== undefined && !isForm) headers.set('Content-Type', 'application/json')

    try {
      return await fetch(url, {
        method,
        headers,
        body: isForm ? body : body === undefined ? undefined : JSON.stringify(body),
      })
    } catch {
      throw new ApiError({ status: 0, codigo: apiErrorCodes.network }, strings.errors.network)
    }
  }

  async function renew() {
    const refreshToken = tokens.readRefreshToken()
    if (!refreshToken) return false

    const response = await send('POST', endpoints.refresh, { body: { tokenRenovacion: refreshToken } })
    if (!response.ok) return false

    const data = await response.json()
    tokens.save({ accessToken: data.tokenAcceso, refreshToken: data.tokenRenovacion })
    return true
  }

  async function execute(method: string, path: string, options: RequestOptions = {}) {
    let response = await send(method, path, options)
    const isRefreshable = !path.startsWith(endpoints.authPrefix) || path === endpoints.logout

    if (response.status === httpStatus.unauthorized && isRefreshable) {
      renewal ??= renew().finally(() => {
        renewal = null
      })
      if (await renewal) {
        response = await send(method, path, options)
      } else {
        tokens.clear()
        onSessionExpired()
      }
    }

    if (!response.ok) {
      const problem: Problem = await response.json().catch(() => ({}))
      throw new ApiError({ ...problem, status: response.status }, strings.errors.generic)
    }
    return response
  }

  async function json<T>(method: string, path: string, options?: RequestOptions): Promise<T> {
    const response = await execute(method, path, options)
    const text = await response.text()
    return (text ? JSON.parse(text) : undefined) as T
  }

  return {
    get: (path, query) => json('GET', path, { query }),
    post: (path, body) => json('POST', path, { body }),
    put: (path, body) => json('PUT', path, { body }),
    delete: (path) => json('DELETE', path),
    download: async (path) => (await execute('GET', path)).blob(),
  }
}
