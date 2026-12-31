import { ArrayNotEmpty, IsArray, IsEmail, IsIn, IsOptional, IsString, Matches, MaxLength } from 'class-validator'
import { PageQuery } from '../common/paging.js'
import { roles, staffRoles, type Role } from '../common/roles.js'

export class UserDto {
  @IsString()
  @Matches(/\S/)
  @MaxLength(150)
  nombreCompleto: string

  @Matches(/^[a-zA-Z0-9._-]{3,50}$/, { message: 'El nombre de usuario admite de 3 a 50 letras, números, puntos o guiones.' })
  nombreUsuario: string

  @IsEmail()
  correo: string

  @IsArray()
  @ArrayNotEmpty()
  @IsIn(staffRoles, { each: true })
  roles: Role[]
}

export class UsersQuery extends PageQuery {
  @IsOptional()
  @IsIn(roles)
  rol?: Role

  @IsOptional()
  @IsIn(['true', 'false'])
  activo?: string
}
