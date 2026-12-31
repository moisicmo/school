export interface Problem {
  status: number
  codigo?: string
  title?: string
  detail?: string
  errores?: { campo: string; mensaje: string }[]
  [key: string]: unknown
}

export class ApiError extends Error {
  readonly status: number
  readonly code: string
  readonly problem: Problem

  constructor(problem: Problem, fallbackMessage: string) {
    super(problem.errores?.[0]?.mensaje ?? problem.detail ?? problem.title ?? fallbackMessage)
    this.status = problem.status
    this.code = problem.codigo ?? ''
    this.problem = problem
  }
}
