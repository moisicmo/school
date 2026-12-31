import { Injectable } from '@nestjs/common'
import { createHash, randomBytes } from 'node:crypto'
import { Database } from '../database/database.js'
import type { SessionPlatform } from '../generated/prisma/enums.js'

const hash = (token: string) => createHash('sha256').update(token).digest('hex')
const newToken = () => randomBytes(48).toString('base64url')

@Injectable()
export class SessionsRepository {
  constructor(private readonly database: Database) {}

  findWithUser(id: string) {
    return this.database.session.findUnique({ where: { id }, include: { user: true } })
  }

  openWithin(limit: number, userId: string, platform: SessionPlatform, description: string) {
    return this.database.$transaction(async (transaction) => {
      await transaction.$queryRaw`SELECT id FROM users WHERE id = ${userId}::uuid FOR UPDATE`
      const open = await transaction.session.findMany({ where: { userId }, orderBy: { usedAt: 'desc' } })
      if (open.length >= limit) return { open }

      const refreshToken = newToken()
      const { id } = await transaction.session.create({ data: { userId, platform, description, refreshHash: hash(refreshToken) } })
      return { id, refreshToken }
    })
  }

  async rotate(refreshToken: string) {
    const current = hash(refreshToken)
    const next = newToken()
    const [session] = await this.database.session.updateManyAndReturn({
      where: { refreshHash: current },
      data: { refreshHash: hash(next), usedAt: new Date() },
    })
    return session && { session, refreshToken: next }
  }

  async close(id: string, userId: string) {
    await this.database.session.deleteMany({ where: { id, userId } })
  }

  async closeAll(userId: string, exceptId?: string) {
    await this.database.session.deleteMany({ where: { userId, id: exceptId ? { not: exceptId } : undefined } })
  }
}
