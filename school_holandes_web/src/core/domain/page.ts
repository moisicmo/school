export interface Page<T> {
  items: T[]
  page: number
  total: number
  totalPages: number
}

export interface PageQuery {
  page: number
  size?: number
  search?: string
}
