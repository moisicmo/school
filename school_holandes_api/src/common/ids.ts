import { ParseUUIDPipe } from '@nestjs/common'
import { notFound } from './problem.js'

export const uuid = new ParseUUIDPipe({ exceptionFactory: notFound })
