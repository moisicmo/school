import { Inject, Injectable } from '@nestjs/common'
import { JwtService } from '@nestjs/jwt'
import type { Session } from '../common/decorators.js'
import { conflict, notFound, Problem, unauthorized } from '../common/problem.js'
import { CONFIG, type Config } from '../config.js'
import { UsersRepository, type User } from '../users/users.repository.js'
import type { ActivationDto, ChangePasswordDto, DeviceDto, LoginDto } from './auth.dto.js'
import { hashPassword, temporaryPassword, verifyPassword } from './passwords.js'
import { SessionsRepository } from './sessions.repository.js'

const accessSeconds = 15 * 60

interface Claims {
  sub: string
  sid?: string
  roles: User['roles']
  name: string
  use: 'access' | 'activation'
}

@Injectable()
export class AuthService {
  private readonly decoyHash = hashPassword(temporaryPassword())

  constructor(
    private readonly users: UsersRepository,
    private readonly sessions: SessionsRepository,
    private readonly jwt: JwtService,
    @Inject(CONFIG) private readonly config: Config,
  ) {}

  async login({ usuario, clave, dispositivo, cerrarSesionId }: LoginDto) {
    const user = await this.users.findByLogin(usuario)
    const isValid = await verifyPassword(clave, user?.passwordHash ?? (await this.decoyHash))
    if (!user || !isValid) throw new Problem(401, 'CREDENCIALES_INVALIDAS', 'Usuario o contraseña incorrectos.')
    if (!user.active) throw new Problem(403, 'CUENTA_INACTIVA', 'La cuenta está desactivada.')
    if (user.state === 'PENDIENTE_ACTIVACION') return this.pendingActivation(user)

    if (cerrarSesionId) await this.sessions.close(cerrarSesionId, user.id)
    return this.startSession(user, dispositivo)
  }

  async activate(token: string, { correo, celular, claveNueva, dispositivo }: ActivationDto) {
    const claims = await this.verify(token, 'activation')
    const user = await this.users.findById(claims.sub)
    if (!user || !user.active) throw unauthorized()
    if (user.state !== 'PENDIENTE_ACTIVACION') throw conflict('La cuenta ya está activada.')
    if (await this.users.isTaken(user.username, correo, user.id)) throw conflict('Ya existe un usuario con ese correo.')
    if (await verifyPassword(claveNueva, user.passwordHash)) throw new Problem(422, 'CLAVE_REPETIDA', 'La contraseña nueva debe ser distinta de la inicial.')

    const activated = await this.users.update(user.id, { email: correo, phone: celular, passwordHash: await hashPassword(claveNueva), state: 'ACTIVO' })
    return this.startSession(activated, dispositivo)
  }

  async refresh(refreshToken: string) {
    const rotated = await this.sessions.rotate(refreshToken)
    const user = rotated && (await this.users.findById(rotated.session.userId))
    if (!rotated || !user?.active) throw new Problem(401, 'SESION_CERRADA', 'La sesión fue cerrada.')
    return this.tokens(user, rotated.session.id, rotated.refreshToken)
  }

  async logout({ sessionId, userId }: Session) {
    await this.sessions.close(sessionId, userId)
  }

  async profile({ userId }: Session) {
    const user = await this.users.findById(userId)
    if (!user) throw notFound()
    return { id: user.id, nombreCompleto: user.fullName, nombreUsuario: user.username, correo: user.email ?? '', celular: user.phone, roles: user.roles }
  }

  async changePassword({ userId, sessionId }: Session, { claveActual, claveNueva }: ChangePasswordDto) {
    const user = await this.users.findById(userId)
    if (!user || !(await verifyPassword(claveActual, user.passwordHash))) throw new Problem(422, 'CLAVE_ACTUAL_INCORRECTA', 'La contraseña actual no es correcta.')
    await this.users.update(userId, { passwordHash: await hashPassword(claveNueva) })
    await this.sessions.closeAll(userId, sessionId)
  }

  async authenticate(token: string): Promise<Session> {
    const claims = await this.verify(token, 'access')
    const session = claims.sid ? await this.sessions.findWithUser(claims.sid) : null
    if (!session?.user.active) throw unauthorized()
    return { userId: session.user.id, sessionId: session.id, roles: session.user.roles }
  }

  private async verify(token: string, use: Claims['use']) {
    const claims = await this.jwt.verifyAsync<Claims>(token).catch(() => undefined)
    if (claims?.use !== use) throw unauthorized()
    return claims
  }

  private async startSession(user: User, device: DeviceDto) {
    const session = await this.sessions.openWithin(this.config.maxSessions, user.id, device.plataforma, device.descripcion)
    if (session.open) {
      throw new Problem(409, 'LIMITE_DISPOSITIVOS', 'Ya tienes la sesión abierta en demasiados dispositivos.', {
        maximo: this.config.maxSessions,
        sesionesAbiertas: session.open.map((item) => ({
          id: item.id,
          plataforma: item.platform,
          descripcion: item.description,
          abiertaEn: item.openedAt,
          ultimoUsoEn: item.usedAt,
        })),
      })
    }
    await this.users.update(user.id, { lastLogin: new Date() })
    return this.tokens(user, session.id, session.refreshToken)
  }

  private async pendingActivation(user: User) {
    return this.response(user, await this.sign(user, 'activation'), null, null, true)
  }

  private async tokens(user: User, sessionId: string, refreshToken: string) {
    return this.response(user, await this.sign(user, 'access', sessionId), refreshToken, sessionId, false)
  }

  private sign(user: User, use: Claims['use'], sid?: string) {
    const claims: Claims = { sub: user.id, sid, roles: user.roles, name: user.fullName, use }
    return this.jwt.signAsync(claims, { expiresIn: accessSeconds })
  }

  private response(user: User, accessToken: string, refreshToken: string | null, sessionId: string | null, requiresActivation: boolean) {
    return {
      tokenAcceso: accessToken,
      tokenRenovacion: refreshToken,
      expiraEn: new Date(Date.now() + accessSeconds * 1000).toISOString(),
      sesionId: sessionId,
      usuario: { id: user.id, nombreCompleto: user.fullName, roles: user.roles, estado: user.state },
      requiereActivacion: requiresActivation,
    }
  }
}
