import type { AcademicYearInput, PeriodInput } from './entities'
import type { AcademicYearRepository } from './repository'

export function createAcademicYearUseCases(repository: AcademicYearRepository) {
  const list = async () => (await repository.list()).sort((a, b) => b.year - a.year)

  return {
    list,
    get: (id: string) => repository.get(id),
    current: async () => (await list()).find((item) => item.state === 'VIGENTE') ?? null,
    create: (input: AcademicYearInput) => repository.create(input),
    savePeriods: (id: string, periods: PeriodInput[]) => repository.savePeriods(id, periods),
    activate: (id: string) => repository.activate(id),
    close: (id: string) => repository.close(id),
  }
}

export type AcademicYearUseCases = ReturnType<typeof createAcademicYearUseCases>
