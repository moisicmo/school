import { setupServer } from 'msw/node'
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest'
import { createDependencies } from '@/app/dependencies'
import { createTokenStorage } from '@/core/storage/token-storage'
import { resetDatabase } from '@/mocks/db'
import { handlers } from '@/mocks/handlers'

const origin = 'http://agenda.test'
const server = setupServer(...handlers)

function memoryStorage(): Storage {
  const values = new Map<string, string>()
  return {
    getItem: (key) => values.get(key) ?? null,
    setItem: (key, value) => void values.set(key, value),
    removeItem: (key) => void values.delete(key),
    clear: () => values.clear(),
    key: () => null,
    length: 0,
  }
}

const tokens = createTokenStorage(memoryStorage())
const onSessionExpired = vi.fn()
const api = createDependencies({ baseUrl: '/api/v1', tokens, onSessionExpired })
const page = { page: 0 }

const signIn = () => api.auth.login({ username: 'admin', password: 'Admin123' })

beforeAll(() => {
  vi.stubGlobal('window', { location: { origin } })
  server.listen({ onUnhandledFrame: 'error' })
})
beforeEach(async () => {
  resetDatabase()
  tokens.clear()
  onSessionExpired.mockClear()
  await signIn()
})
afterAll(() => server.close())

describe('session', () => {
  it('rejects wrong credentials', async () => {
    await expect(api.auth.login({ username: 'admin', password: 'no' })).rejects.toMatchObject({ code: 'CREDENCIALES_INVALIDAS' })
  })

  it('rejects accounts without panel access', async () => {
    await expect(api.auth.login({ username: 'arojas', password: 'Admin123' })).rejects.toThrow()
    expect(tokens.readAccessToken()).toBeNull()
  })

  it('renews an expired access token', async () => {
    tokens.save({ accessToken: 'expired' })
    await expect(api.users.search(page)).resolves.toMatchObject({ total: 5 })
    expect(onSessionExpired).not.toHaveBeenCalled()
  })

  it('ends the session when it cannot be renewed', async () => {
    tokens.save({ accessToken: 'expired', refreshToken: 'revoked' })
    await expect(api.users.search(page)).rejects.toMatchObject({ status: 401 })
    expect(onSessionExpired).toHaveBeenCalledOnce()
  })
})

describe('academic rules', () => {
  it('returns levels with their sections', async () => {
    const levels = await api.courses.levels('g-2027')
    expect(levels[1].courses[0].sections.map((section) => section.name)).toEqual(['A', 'B'])
  })

  it('prevents a teacher from having two classes at once', async () => {
    await api.assignments.assign({ sectionId: 's-1sb', subjectId: 'm-mat', teacherId: 'u-ana', startDate: '2027-02-01' })
    await expect(api.schedule.setCell('s-1sb', 1, 'b-1', 'm-mat')).rejects.toMatchObject({ status: 409 })
    await api.schedule.setCell('s-1sb', 2, 'b-1', 'm-mat')
    await expect(api.schedule.cells('s-1sb')).resolves.toMatchObject([{ day: 2, subjectId: 'm-mat', teacherName: 'Ana Rojas' }])
  })

  it('keeps a section that has students', async () => {
    await expect(api.courses.deleteSection('s-1sa')).rejects.toMatchObject({ status: 409 })
  })

  it('allows only one current academic year', async () => {
    await api.academicYears.create({ year: 2028, startDate: '2028-02-01', endDate: '2028-12-01' })
    const [next] = await api.academicYears.list()
    await expect(api.academicYears.activate(next.id)).rejects.toMatchObject({ status: 409 })
  })
})

describe('people', () => {
  it('keeps the course history when a student changes section', async () => {
    await api.students.changeCourse(1001, { sectionId: 's-1sb', startDate: '2027-03-01' })
    const { items } = await api.students.search({ ...page, search: '1001' })
    expect(items[0].enrollment?.sectionId).toBe('s-1sb')
    expect(items[0].history).toHaveLength(2)
  })

  it('returns the initial credential of a new guardian', async () => {
    const credential = await api.guardians.create({
      documentId: '999',
      firstNames: 'Julia',
      lastNames: 'Salinas',
      phone: '70000000',
      studentCode: 1003,
      relationship: 'MADRE',
    })
    expect(credential.username).toBe('999')
    expect(credential.password).toHaveLength(8)
  })
})

describe('settings and imports', () => {
  it('handles the absence of an external link', async () => {
    await api.settings.removeExternalLink()
    await expect(api.settings.externalLink()).resolves.toBeNull()
  })

  it('reports the rows that could not be imported', async () => {
    const file = new File(['codigo,nombres,apellidos,curso,paralelo\n1,A,B,C,D\n2,,,,'], 'alumnos.csv')
    await api.imports.upload('ALUMNOS', file)
    await vi.waitFor(async () => {
      const { items } = await api.imports.list(page)
      expect(items[0]).toMatchObject({ state: 'TERMINADA', created: 1, failed: 1 })
    })
  })
})

describe('account deletion', () => {
  it('removes the guardian only after the school approves it', async () => {
    tokens.clear()
    await api.deletion.submit({ username: '4567890', password: 'Padre123', reason: 'Cambio de colegio' })
    expect(tokens.readAccessToken()).toBeNull()

    await signIn()
    const { items } = await api.deletion.pending(page)
    expect(items[0].children.map((child) => child.otherActiveGuardians)).toEqual([0, 0])

    await api.deletion.approve(items[0])
    await expect(api.guardians.search(page)).resolves.toMatchObject({ total: 0 })
    await expect(api.auth.login({ username: '4567890', password: 'Padre123' })).rejects.toMatchObject({ code: 'CREDENCIALES_INVALIDAS' })
  })
})

describe('kardex', () => {
  const all = { includeVoided: true }
  const signInAsDirector = () => api.auth.login({ username: 'mpaz', password: 'Admin123' })

  it('is hidden from administrative accounts', async () => {
    await expect(api.kardex.find(1001, all, page)).rejects.toMatchObject({ status: 403 })
  })

  it('does not count voided or corrected incidents', async () => {
    await signInAsDirector()
    const result = await api.kardex.find(1001, all, page)
    expect(result.totals).toEqual({ FALTA: 1, ATRASO: 1, TAREA_NO_HECHA: 1, LICENCIA: 1 })
    expect(result.incidents.total).toBe(6)
  })

  it('gives the director read access only', async () => {
    await signInAsDirector()
    await expect(api.students.search(page)).resolves.toMatchObject({ total: 4 })
    await expect(api.academicYears.get('g-2027')).resolves.toMatchObject({ year: 2027 })
    await expect(api.students.withdraw(1001, '2027-03-01', 'x')).rejects.toMatchObject({ status: 403 })
  })

  it('generates a downloadable PDF', async () => {
    await signInAsDirector()
    const job = await api.kardex.requestExport(1001, all)
    await vi.waitFor(async () => {
      const status = await api.kardex.exportStatus(job.id)
      expect(status.state).toBe('LISTA')
      expect(status.downloadUrl).toContain('data:application/pdf;base64,')
    })
  })
})
