import { CanActivate, ExecutionContext, Injectable } from '@nestjs/common'
import { Reflector } from '@nestjs/core'
import { IS_PUBLIC, ROLES } from '../common/decorators.js'
import { Problem, unauthorized } from '../common/problem.js'
import type { Role } from '../common/roles.js'
import { AuthService } from './auth.service.js'

@Injectable()
export class AuthGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly auth: AuthService,
  ) {}

  async canActivate(context: ExecutionContext) {
    const targets = [context.getHandler(), context.getClass()]
    if (this.reflector.getAllAndOverride<boolean>(IS_PUBLIC, targets)) return true

    const request = context.switchToHttp().getRequest()
    const [scheme, token] = String(request.headers.authorization ?? '').split(' ')
    if (scheme !== 'Bearer' || !token) throw unauthorized()
    request.session = await this.auth.authenticate(token)

    const allowed = this.reflector.getAllAndOverride<Role[]>(ROLES, targets)
    if (allowed && !allowed.some((role) => request.session.roles.includes(role))) {
      throw new Problem(403, 'SIN_PERMISO', 'No tienes permiso para esta acción.')
    }
    return true
  }
}
