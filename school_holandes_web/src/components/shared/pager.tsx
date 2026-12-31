import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import type { Page } from '@/core/domain/page'

interface Props {
  result: Page<unknown>
  onChange: (page: number) => void
}

export function Pager({ result, onChange }: Props) {
  const totalPages = Math.max(result.totalPages, 1)

  return (
    <div className="flex flex-wrap items-center justify-between gap-2 text-sm text-muted-foreground">
      <span>{strings.common.records(result.total)}</span>
      <div className="flex items-center gap-2">
        <Button variant="outline" size="sm" disabled={result.page === 0} onClick={() => onChange(result.page - 1)}>
          {strings.actions.previous}
        </Button>
        <span>{strings.common.pageOf(result.page + 1, totalPages)}</span>
        <Button variant="outline" size="sm" disabled={result.page + 1 >= totalPages} onClick={() => onChange(result.page + 1)}>
          {strings.actions.next}
        </Button>
      </div>
    </div>
  )
}
