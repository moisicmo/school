import { Body, Controller, Get, HttpCode, Post } from '@nestjs/common'
import { IsIn, IsOptional, IsString, IsUUID, Matches, MaxLength } from 'class-validator'
import { Roles } from '../common/decorators.js'
import { Problem } from '../common/problem.js'
import { roles, type Role } from '../common/roles.js'
import { DevicesRepository } from '../devices/devices.repository.js'
import { UsersRepository } from '../users/users.repository.js'
import { PushSender } from './push-sender.js'

export class PushDto {
  @IsString()
  @Matches(/\S/)
  @MaxLength(100)
  titulo: string

  @IsString()
  @Matches(/\S/)
  @MaxLength(500)
  texto: string

  @IsOptional()
  @IsIn(roles)
  rol?: Role

  @IsOptional()
  @IsUUID()
  usuarioId?: string
}

@Roles('ADMINISTRATIVO')
@Controller('notificaciones')
export class PushController {
  constructor(
    private readonly devices: DevicesRepository,
    private readonly users: UsersRepository,
    private readonly sender: PushSender,
  ) {}

  @Get('destinatarios')
  async recipients() {
    const counts = new Map<string, number>()
    const devices = await this.devices.findForUsers()
    devices.forEach((device) => counts.set(device.userId, (counts.get(device.userId) ?? 0) + 1))
    const users = await this.users.findMany({ active: true, id: { in: [...counts.keys()] } })
    return {
      simulado: this.sender.isSimulated,
      usuarios: users.map((user) => ({ id: user.id, nombreCompleto: user.fullName, roles: user.roles, dispositivos: counts.get(user.id) })),
    }
  }

  @Post('push')
  @HttpCode(200)
  async send(@Body() { titulo, texto, rol, usuarioId }: PushDto) {
    const users = await this.users.findMany({ active: true, id: usuarioId, roles: rol ? { has: rol } : undefined })
    const devices = await this.devices.findForUsers(users.map((user) => user.id))
    if (devices.length === 0) throw new Problem(422, 'SIN_DESTINATARIOS', 'Ningún destinatario tiene un celular registrado.')

    const result = await this.sender.send(
      devices.map((device) => device.token),
      { title: titulo, body: texto },
    )
    await this.devices.removeTokens(result.invalidTokens)
    return { enviados: result.sent, fallidos: result.failed, simulado: this.sender.isSimulated }
  }
}
