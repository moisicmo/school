import { Type } from 'class-transformer'
import { IsDefined, IsEmail, IsIn, IsOptional, IsString, IsUUID, MaxLength, MinLength, ValidateNested } from 'class-validator'
import { SessionPlatform } from '../generated/prisma/enums.js'
import { minPasswordLength } from './passwords.js'

export class DeviceDto {
  @IsIn(Object.values(SessionPlatform))
  plataforma: SessionPlatform

  @IsString()
  @MaxLength(100)
  descripcion: string
}

export class LoginDto {
  @IsString()
  @MaxLength(150)
  usuario: string

  @IsString()
  @MaxLength(200)
  clave: string

  @IsDefined()
  @ValidateNested()
  @Type(() => DeviceDto)
  dispositivo: DeviceDto

  @IsOptional()
  @IsUUID()
  cerrarSesionId?: string | null
}

export class RefreshDto {
  @IsString()
  tokenRenovacion: string
}

export class ActivationDto {
  @IsEmail()
  correo: string

  @IsString()
  @MinLength(7)
  @MaxLength(20)
  celular: string

  @IsString()
  @MinLength(minPasswordLength)
  @MaxLength(200)
  claveNueva: string

  @IsDefined()
  @ValidateNested()
  @Type(() => DeviceDto)
  dispositivo: DeviceDto
}

export class ChangePasswordDto {
  @IsString()
  claveActual: string

  @IsString()
  @MinLength(minPasswordLength)
  @MaxLength(200)
  claveNueva: string
}
