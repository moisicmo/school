import { Injectable } from '@nestjs/common'
import { Database } from '../database/database.js'
import type { Prisma, User } from '../generated/prisma/client.js'
import type { Role } from '../generated/prisma/enums.js'

export type { User }

export const normalizeLogin = (value: string) => value.trim().toLowerCase()

const normalized = <Data extends { username?: string; email?: string | null }>(data: Data) => ({
  ...data,
  ...(data.username !== undefined && { username: normalizeLogin(data.username) }),
  ...(data.email && { email: normalizeLogin(data.email) }),
})

@Injectable()
export class UsersRepository {
  constructor(private readonly database: Database) {}

  count() {
    return this.database.user.count()
  }

  findMany(where: Prisma.UserWhereInput = {}) {
    return this.database.user.findMany({ where, orderBy: { fullName: 'asc' } })
  }

  withRole(role: Role) {
    return this.findMany({ roles: { has: role } })
  }

  findById(id: string) {
    return this.database.user.findUnique({ where: { id } })
  }

  findByLogin(login: string) {
    const value = normalizeLogin(login)
    return this.database.user.findFirst({ where: { OR: [{ username: value }, { email: value }] } })
  }

  async isTaken(username: string, email: string | null, exceptId?: string) {
    const values = [username, email].filter((value): value is string => Boolean(value)).map(normalizeLogin)
    const found = await this.database.user.count({
      where: { id: exceptId ? { not: exceptId } : undefined, OR: [{ username: { in: values } }, { email: { in: values } }] },
    })
    return found > 0
  }

  insert(data: Prisma.UserCreateInput) {
    return this.database.user.create({ data: normalized(data) })
  }

  update(id: string, data: Prisma.UserUpdateInput) {
    return this.database.user.update({ where: { id }, data: normalized(data as { username?: string; email?: string | null }) })
  }
}
