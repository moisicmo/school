import { Type } from 'class-transformer'
import { IsInt, IsOptional, IsString, Max, Min } from 'class-validator'

export class PageQuery {
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  pagina = 0

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100)
  tamanio = 20

  @IsOptional()
  @IsString()
  buscar?: string
}

const normalize = (value: string) => value.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase()

export function matches(search: string | undefined, ...values: unknown[]) {
  return !search || normalize(values.join(' ')).includes(normalize(search))
}

export function paginate<Item>(items: Item[], { pagina, tamanio }: PageQuery) {
  return {
    contenido: items.slice(pagina * tamanio, (pagina + 1) * tamanio),
    pagina,
    tamanio,
    total: items.length,
    totalPaginas: Math.ceil(items.length / tamanio),
  }
}
