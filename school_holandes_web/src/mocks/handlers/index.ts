import { env } from '@/core/config/env'
import { academicHandlers } from './academic'
import { deletionHandlers } from './deletion'
import { identityHandlers } from './identity'
import { importHandlers } from './imports'
import { kardexHandlers } from './kardex'
import { peopleHandlers } from './people'
import { settingsHandlers } from './settings'

const allHandlers = [...identityHandlers, ...settingsHandlers, ...academicHandlers, ...peopleHandlers, ...importHandlers, ...deletionHandlers, ...kardexHandlers]

const realRoutes = ['/auth/login', '/auth/logout', '/auth/renovar', '/auth/activacion', '/mi/perfil', '/mi/clave', '/usuarios', '/tutores']

const isServedByBackend = (path: string) => realRoutes.some((route) => path.includes(`${env.apiBaseUrl}${route}`))

export const handlers = env.realAuth ? allHandlers.filter((handler) => !isServedByBackend(String(handler.info.path))) : allHandlers
