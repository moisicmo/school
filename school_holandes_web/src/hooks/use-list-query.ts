import { useEffect, useState } from 'react'
import { pagination } from '@/core/constants/api'

const searchDelay = 300

export function useListQuery() {
  const [text, setText] = useState('')
  const [search, setSearch] = useState('')
  const [page, setPage] = useState<number>(pagination.firstPage)

  useEffect(() => {
    const timer = setTimeout(() => {
      setSearch(text.trim())
      setPage(pagination.firstPage)
    }, searchDelay)
    return () => clearTimeout(timer)
  }, [text])

  return { text, setText, search, page, setPage }
}
