import { ArgumentsHost, Catch, ExceptionFilter, HttpException, Logger } from '@nestjs/common'
import { Prisma } from '../generated/prisma/client.js'

export class Problem extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    detail: string,
    readonly extra: Record<string, unknown> = {},
  ) {
    super(detail)
  }
}

export const notFound = () => new Problem(404, 'NO_ENCONTRADO', 'El registro no existe.')
export const conflict = (detail: string) => new Problem(409, 'CONFLICTO', detail)
export const unauthorized = () => new Problem(401, 'NO_AUTENTICADO', 'La sesión no es válida.')

@Catch()
export class ProblemFilter implements ExceptionFilter {
  private readonly logger = new Logger(ProblemFilter.name)

  catch(error: unknown, host: ArgumentsHost) {
    const response = host.switchToHttp().getResponse()
    const problem = this.toProblem(error)
    response.status(problem.status).json({
      status: problem.status,
      codigo: problem.code,
      title: problem.message,
      detail: problem.message,
      ...problem.extra,
    })
  }

  private toProblem(error: unknown) {
    if (error instanceof Problem) return error
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') return conflict('Ya existe un registro con esos datos.')
    if (error instanceof HttpException) {
      const status = error.getStatus()
      const body = error.getResponse()
      const message = typeof body === 'object' && 'message' in body ? [body.message].flat().join('. ') : error.message
      if (status === 429) return new Problem(status, 'DEMASIADOS_INTENTOS', 'Demasiados intentos. Espera un momento.')
      return new Problem(status, 'SOLICITUD_INVALIDA', message)
    }
    this.logger.error(error)
    return new Problem(500, 'ERROR_INTERNO', 'Ocurrió un error inesperado.')
  }
}
