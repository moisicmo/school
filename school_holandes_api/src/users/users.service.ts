import { Injectable } from '@nestjs/common'
import { hashPassword, temporaryPassword } from '../auth/passwords.js'
import { SessionsRepository } from '../auth/sessions.repository.js'
import { matches, paginate } from '../common/paging.js'
import { conflict, notFound, Problem } from '../common/problem.js'
import type { UserDto, UsersQuery } from './users.dto.js'
import { UsersRepository, type User } from './users.repository.js'

const toResponse = (user: User) => ({
  id: user.id,
  nombreCompleto: user.fullName,
  nombreUsuario: user.username,
  correo: user.email ?? '',
  roles: user.roles,
  estado: user.state,
  activo: user.active,
  ultimoIngreso: user.lastLogin,
})

@Injectable()
export class UsersService {
  constructor(
    private readonly users: UsersRepository,
    private readonly sessions: SessionsRepository,
  ) {}

  async search(query: UsersQuery) {
    const users = await this.users.findMany({
      NOT: { roles: { has: 'PADRE' } },
      roles: query.rol ? { has: query.rol } : undefined,
      active: query.activo ? query.activo === 'true' : undefined,
    })
    const items = users.filter((user) => matches(query.buscar, user.fullName, user.username, user.email))
    return paginate(items.map(toResponse), query)
  }

  async create({ nombreCompleto, nombreUsuario, correo, roles }: UserDto) {
    await this.ensureUnique(nombreUsuario, correo)
    const password = temporaryPassword()
    const user = await this.users.insert({
      username: nombreUsuario,
      email: correo,
      fullName: nombreCompleto,
      roles,
      passwordHash: await hashPassword(password),
    })
    return { ...toResponse(user), credencialInicial: password }
  }

  async update(id: string, { nombreCompleto, nombreUsuario, correo, roles }: UserDto) {
    await this.find(id)
    await this.ensureUnique(nombreUsuario, correo, id)
    return toResponse(await this.users.update(id, { fullName: nombreCompleto, username: nombreUsuario, email: correo, roles }))
  }

  async setActive(id: string, active: boolean, currentUserId: string) {
    if (!active && id === currentUserId) throw new Problem(422, 'REGLA_DE_NEGOCIO', 'No puedes desactivar tu propia cuenta.')
    await this.find(id)
    await this.users.update(id, { active })
    if (!active) await this.sessions.closeAll(id)
  }

  async resetPassword(id: string) {
    await this.find(id)
    const password = temporaryPassword()
    await this.users.update(id, { passwordHash: await hashPassword(password), state: 'PENDIENTE_ACTIVACION' })
    await this.sessions.closeAll(id)
    return { credencialInicial: password }
  }

  private async find(id: string) {
    const user = await this.users.findById(id)
    if (!user || user.roles.includes('PADRE')) throw notFound()
    return user
  }

  private async ensureUnique(username: string, email: string, exceptId?: string) {
    if (await this.users.isTaken(username, email, exceptId)) throw conflict('Ya existe un usuario con ese nombre de usuario o correo.')
  }
}
