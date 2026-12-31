import type { AcademicYear, AcademicYearInput, PeriodInput } from './entities'

export interface AcademicYearRepository {
  list(): Promise<AcademicYear[]>
  get(id: string): Promise<AcademicYear>
  create(input: AcademicYearInput): Promise<void>
  savePeriods(id: string, periods: PeriodInput[]): Promise<void>
  activate(id: string): Promise<void>
  close(id: string): Promise<void>
}
