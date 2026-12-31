import { Body, Controller, Get, Headers, HttpCode, Post, Put } from '@nestjs/common'
import { Throttle } from '@nestjs/throttler'
import { CurrentSession, Public, type Session } from '../common/decorators.js'
import { ActivationDto, ChangePasswordDto, LoginDto, RefreshDto } from './auth.dto.js'
import { AuthService } from './auth.service.js'

const credentialLimit = { default: { limit: 10, ttl: 60_000 } }

@Controller()
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Public()
  @Throttle(credentialLimit)
  @Post('auth/login')
  @HttpCode(200)
  login(@Body() body: LoginDto) {
    return this.auth.login(body)
  }

  @Public()
  @Throttle(credentialLimit)
  @Post('auth/activacion')
  @HttpCode(200)
  activate(@Headers('authorization') header = '', @Body() body: ActivationDto) {
    return this.auth.activate(header.replace('Bearer ', ''), body)
  }

  @Public()
  @Post('auth/renovar')
  @HttpCode(200)
  refresh(@Body() body: RefreshDto) {
    return this.auth.refresh(body.tokenRenovacion)
  }

  @Post('auth/logout')
  @HttpCode(204)
  logout(@CurrentSession() session: Session) {
    return this.auth.logout(session)
  }

  @Get('mi/perfil')
  profile(@CurrentSession() session: Session) {
    return this.auth.profile(session)
  }

  @Throttle(credentialLimit)
  @Put('mi/clave')
  @HttpCode(204)
  changePassword(@CurrentSession() session: Session, @Body() body: ChangePasswordDto) {
    return this.auth.changePassword(session, body)
  }
}
