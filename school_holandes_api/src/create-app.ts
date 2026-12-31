import { ValidationPipe } from '@nestjs/common'
import { NestFactory } from '@nestjs/core'
import helmet from 'helmet'
import 'reflect-metadata'
import { AppModule } from './app.module.js'
import { ProblemFilter } from './common/problem.js'
import type { Config } from './config.js'

export async function createApp(config: Config, logger?: false) {
  const app = await NestFactory.create(AppModule.register(config), { logger, abortOnError: false })
  app.setGlobalPrefix('api/v1')
  app.use(helmet())
  app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true }))
  app.useGlobalFilters(new ProblemFilter())
  app.enableShutdownHooks()
  return app
}
