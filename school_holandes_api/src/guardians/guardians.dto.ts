import { Type } from 'class-transformer'
import { ArrayNotEmpty, IsArray, IsEmail, IsIn, IsInt, IsOptional, IsString, Matches, MaxLength, ValidateNested } from 'class-validator'
import { Relationship } from '../generated/prisma/enums.js'

export class RelationshipDto {
  @IsIn(Object.values(Relationship))
  parentesco: Relationship
}

export class ChildDto extends RelationshipDto {
  @IsInt()
  codigo: number
}

export class GuardianProfileDto {
  @IsString()
  @Matches(/\S/)
  @MaxLength(100)
  nombres: string

  @IsString()
  @Matches(/\S/)
  @MaxLength(100)
  apellidos: string

  @IsOptional()
  @IsEmail()
  correo?: string | null

  @IsString()
  @MaxLength(20)
  celular: string
}

export class GuardianDto extends GuardianProfileDto {
  @Matches(/^[a-zA-Z0-9-]{4,20}$/, { message: 'El documento admite de 4 a 20 letras, números o guiones.' })
  documentoIdentidad: string

  @IsArray()
  @ArrayNotEmpty()
  @ValidateNested({ each: true })
  @Type(() => ChildDto)
  hijos: ChildDto[]
}
