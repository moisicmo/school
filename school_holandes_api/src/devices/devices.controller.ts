import { Body, Controller, Delete, HttpCode, Param, Post, Res } from '@nestjs/common'
import { IsIn, IsOptional, IsString, MaxLength, MinLength } from 'class-validator'
import { CurrentSession, type Session } from '../common/decorators.js'
import { uuid } from '../common/ids.js'
import { notFound } from '../common/problem.js'
import { DevicePlatform } from '../generated/prisma/enums.js'
import { DevicesRepository } from './devices.repository.js'

export class DeviceRegistrationDto {
  @IsString()
  @MinLength(1)
  @MaxLength(500)
  tokenPush: string

  @IsIn(Object.values(DevicePlatform))
  plataforma: DevicePlatform

  @IsOptional()
  @IsString()
  @MaxLength(100)
  descripcion?: string | null
}

@Controller('mi/dispositivos')
export class DevicesController {
  constructor(private readonly devices: DevicesRepository) {}

  @Post()
  async register(@CurrentSession() session: Session, @Body() body: DeviceRegistrationDto, @Res({ passthrough: true }) response: { status(code: number): unknown }) {
    response.status((await this.devices.findByToken(body.tokenPush)) ? 200 : 201)
    const device = await this.devices.upsert(body.tokenPush, {
      userId: session.userId,
      sessionId: session.sessionId,
      platform: body.plataforma,
      description: body.descripcion ?? null,
    })
    return { id: device.id, tokenPush: device.token, plataforma: device.platform, descripcion: device.description, registradoEn: device.registeredAt }
  }

  @Delete(':id')
  @HttpCode(204)
  async remove(@CurrentSession() session: Session, @Param('id', uuid) id: string) {
    if (!(await this.devices.remove(id, session.userId))) throw notFound()
  }
}
