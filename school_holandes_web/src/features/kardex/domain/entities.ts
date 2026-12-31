import type { Page } from '@/core/domain/page'

export const incidentTypes = ['FALTA', 'ATRASO', 'LICENCIA', 'FALTANTE_DIA', 'TAREA_NO_HECHA'] as const

export type IncidentType = (typeof incidentTypes)[number] | 'LLAMADA_ATENCION' | 'FELICITACION' | 'PRESENTE'

export type IncidentState = 'VIGENTE' | 'CORREGIDA' | 'ANULADA'

export interface IncidentChange {
  newType?: IncidentType | null
  reason: string
  author: string
  date: string
}

export interface Incident {
  date: string
  time?: string | null
  originalType: IncidentType
  currentType: IncidentType
  state: IncidentState
  subject?: string | null
  description?: string | null
  author: string
  changes: IncidentChange[]
}

export interface Kardex {
  student: { code: number; fullName: string; section: string }
  totals: Partial<Record<IncidentType, number>>
  incidents: Page<Incident>
}

export interface KardexFilters {
  periodId?: string
  type?: IncidentType
  subjectId?: string
  includeVoided: boolean
}

export interface KardexExport {
  id: string
  state: 'EN_PROCESO' | 'LISTA' | 'FALLIDA' | 'VENCIDA'
  downloadUrl?: string | null
}
