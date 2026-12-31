import { Injectable } from '@nestjs/common'
import { Database } from '../database/database.js'
import type { DevicePlatform } from '../generated/prisma/enums.js'

interface Registration {
  userId: string
  sessionId: string
  platform: DevicePlatform
  description: string | null
}

@Injectable()
export class DevicesRepository {
  constructor(private readonly database: Database) {}

  findByToken(token: string) {
    return this.database.device.findUnique({ where: { token } })
  }

  findForUsers(userIds?: string[]) {
    return this.database.device.findMany({ where: { userId: userIds && { in: userIds } } })
  }

  upsert(token: string, registration: Registration) {
    return this.database.device.upsert({ where: { token }, create: { token, ...registration }, update: registration })
  }

  async remove(id: string, userId: string) {
    const { count } = await this.database.device.deleteMany({ where: { id, userId } })
    return count > 0
  }

  async removeTokens(tokens: string[]) {
    await this.database.device.deleteMany({ where: { token: { in: tokens } } })
  }
}
