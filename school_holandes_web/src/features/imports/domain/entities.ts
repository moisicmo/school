export type ImportType = 'ESTRUCTURA' | 'HORARIO' | 'ALUMNOS' | 'TUTORES'

export type ImportState = 'EN_PROCESO' | 'TERMINADA' | 'RECHAZADA'

export interface ImportJob {
  id: string
  fileName: string
  type: ImportType
  state: ImportState
  created: number
  updated: number
  failed: number
  rejectionReason?: string | null
  startedAt: string
}

export interface ImportRowError {
  row: number
  reason: string
}
