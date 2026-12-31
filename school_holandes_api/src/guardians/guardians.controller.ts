import { Body, Controller, Delete, Get, HttpCode, Param, ParseIntPipe, Post, Put, Query } from '@nestjs/common'
import { uuid } from '../common/ids.js'
import { PageQuery } from '../common/paging.js'
import { Roles } from '../common/decorators.js'
import { GuardianDto, GuardianProfileDto, RelationshipDto } from './guardians.dto.js'
import { GuardiansService } from './guardians.service.js'

@Roles('ADMINISTRATIVO')
@Controller('tutores')
export class GuardiansController {
  constructor(private readonly guardians: GuardiansService) {}

  @Get()
  search(@Query() query: PageQuery) {
    return this.guardians.search(query)
  }

  @Post()
  create(@Body() body: GuardianDto) {
    return this.guardians.create(body)
  }

  @Put(':id')
  update(@Param('id', uuid) id: string, @Body() body: GuardianProfileDto) {
    return this.guardians.update(id, body)
  }

  @Put(':id/alumnos/:code')
  @HttpCode(200)
  link(@Param('id', uuid) id: string, @Param('code', ParseIntPipe) code: number, @Body() body: RelationshipDto) {
    return this.guardians.link(id, code, body.parentesco)
  }

  @Delete(':id/alumnos/:code')
  @HttpCode(204)
  unlink(@Param('id', uuid) id: string, @Param('code', ParseIntPipe) code: number) {
    return this.guardians.unlink(id, code)
  }
}
