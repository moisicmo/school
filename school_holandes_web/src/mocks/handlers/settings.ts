import { db } from '../db'
import { MockProblem, route } from '../http'

const maxLogoBytes = 300 * 1024

const toDataUrl = async (file: File) => {
  const bytes = new Uint8Array(await file.arrayBuffer())
  return `data:${file.type};base64,${btoa(Array.from(bytes, (byte) => String.fromCharCode(byte)).join(''))}`
}

const toSchool = () => {
  const { logo, ...school } = db().school
  return { ...school, logo: logo ? { url: logo, expiraEn: new Date(Date.now() + 15 * 60_000).toISOString() } : null }
}

export const settingsHandlers = [
  route('get', '/colegio', toSchool),
  route('put', '/colegio', async ({ json }) => {
    Object.assign(db().school, await json())
    return toSchool()
  }),
  route('put', '/colegio/logo', async ({ request }) => {
    const file = (await request.formData()).get('archivo') as File
    if (!['image/png', 'image/jpeg', 'image/svg+xml'].includes(file.type)) {
      throw new MockProblem(415, 'TIPO_ARCHIVO_NO_PERMITIDO', 'Usa una imagen PNG, JPG o SVG.')
    }
    if (file.size > maxLogoBytes) throw new MockProblem(413, 'ARCHIVO_DEMASIADO_GRANDE', 'La imagen supera los 300 KB.')
    db().school.logo = await toDataUrl(file)
    return toSchool().logo
  }),
  route('get', '/enlace-externo', () => db().link ?? undefined),
  route('put', '/enlace-externo', async ({ json }) => {
    db().link = await json<{ url: string; texto: string }>()
    return db().link
  }),
  route('delete', '/enlace-externo', () => {
    db().link = null
  }),
]
