export type AcademicYearState = 'BORRADOR' | 'VIGENTE' | 'CERRADA'

export interface Period {
  id: string
  name: string
  order: number
  startDate: string
  endDate: string
}

export interface AcademicYear {
  id: string
  year: number
  startDate: string
  endDate: string
  state: AcademicYearState
  periods: Period[]
}

export type PeriodInput = Omit<Period, 'id'>

export type AcademicYearInput = Pick<AcademicYear, 'year' | 'startDate' | 'endDate'>
