import { Injectable } from '@nestjs/common'
import { hashPassword, temporaryPassword } from '../auth/passwords.js'
import { matches, paginate, type PageQuery } from '../common/paging.js'
import { conflict, notFound } from '../common/problem.js'
import { Database } from '../database/database.js'
import type { GuardianChild, User } from '../generated/prisma/client.js'
import type { Relationship } from '../generated/prisma/enums.js'
import { normalizeLogin, UsersRepository } from '../users/users.repository.js'
import type { GuardianDto, GuardianProfileDto } from './guardians.dto.js'

type Guardian = User & { children: GuardianChild[] }

const withChildren = { children: { orderBy: { studentCode: 'asc' } } } as const

const toResponse = (user: Guardian) => ({
  id: user.id,
  documentoIdentidad: user.username,
  nombres: user.firstNames,
  apellidos: user.lastNames,
  correo: user.email,
  celular: user.phone,
  estadoCuenta: !user.active ? 'INACTIVO' : user.state,
  hijos: user.children.map((child) => ({ codigo: child.studentCode, nombreCompleto: `Alumno ${child.studentCode}`, parentesco: child.relationship })),
})

@Injectable()
export class GuardiansService {
  constructor(
    private readonly users: UsersRepository,
    private readonly database: Database,
  ) {}

  async search(query: PageQuery) {
    const users = await this.database.user.findMany({ where: { roles: { has: 'PADRE' } }, include: withChildren, orderBy: { fullName: 'asc' } })
    const items = users.filter((user) => matches(query.buscar, user.firstNames, user.lastNames, user.username))
    return paginate(items.map(toResponse), query)
  }

  async create(input: GuardianDto) {
    const email = input.correo || null
    if (await this.users.isTaken(input.documentoIdentidad, email)) throw conflict('Ya existe una cuenta con ese documento o correo.')
    const password = temporaryPassword()
    const user = await this.database.user.create({
      data: {
        username: normalizeLogin(input.documentoIdentidad),
        email: email && normalizeLogin(email),
        fullName: `${input.nombres} ${input.apellidos}`,
        firstNames: input.nombres,
        lastNames: input.apellidos,
        phone: input.celular,
        roles: ['PADRE'],
        passwordHash: await hashPassword(password),
        children: { create: input.hijos.map((child) => ({ studentCode: child.codigo, relationship: child.parentesco })) },
      },
      include: withChildren,
    })
    return { ...toResponse(user), credencialInicial: password }
  }

  async update(id: string, input: GuardianProfileDto) {
    const user = await this.find(id)
    const email = input.correo || null
    if (await this.users.isTaken(user.username, email, id)) throw conflict('Ya existe una cuenta con ese correo.')
    await this.users.update(id, {
      email,
      phone: input.celular,
      firstNames: input.nombres,
      lastNames: input.apellidos,
      fullName: `${input.nombres} ${input.apellidos}`,
    })
    return toResponse(await this.find(id))
  }

  async link(id: string, studentCode: number, relationship: Relationship) {
    await this.find(id)
    await this.database.guardianChild.upsert({
      where: { userId_studentCode: { userId: id, studentCode } },
      create: { userId: id, studentCode, relationship },
      update: { relationship },
    })
  }

  async unlink(id: string, studentCode: number) {
    await this.find(id)
    await this.database.guardianChild.deleteMany({ where: { userId: id, studentCode } })
  }

  private async find(id: string) {
    const user = await this.database.user.findUnique({ where: { id }, include: withChildren })
    if (!user?.roles.includes('PADRE')) throw notFound()
    return user
  }
}
