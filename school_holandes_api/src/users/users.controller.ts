import { Body, Controller, Get, HttpCode, Param, Post, Put, Query } from '@nestjs/common'
import { CurrentSession, Roles, type Session } from '../common/decorators.js'
import { uuid } from '../common/ids.js'
import { UserDto, UsersQuery } from './users.dto.js'
import { UsersService } from './users.service.js'

@Roles('ADMINISTRATIVO')
@Controller('usuarios')
export class UsersController {
  constructor(private readonly users: UsersService) {}

  @Get()
  search(@Query() query: UsersQuery) {
    return this.users.search(query)
  }

  @Post()
  create(@Body() body: UserDto) {
    return this.users.create(body)
  }

  @Put(':id')
  update(@Param('id', uuid) id: string, @Body() body: UserDto) {
    return this.users.update(id, body)
  }

  @Post(':id/activar')
  @HttpCode(204)
  activate(@Param('id', uuid) id: string, @CurrentSession() session: Session) {
    return this.users.setActive(id, true, session.userId)
  }

  @Post(':id/desactivar')
  @HttpCode(204)
  deactivate(@Param('id', uuid) id: string, @CurrentSession() session: Session) {
    return this.users.setActive(id, false, session.userId)
  }

  @Post(':id/restablecer-clave')
  @HttpCode(200)
  resetPassword(@Param('id', uuid) id: string) {
    return this.users.resetPassword(id)
  }
}
