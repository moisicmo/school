import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { useState } from 'react'
import { useDependencies } from '@/app/dependencies-context'
import { DataTable } from '@/components/shared/data-table'
import { Pager } from '@/components/shared/pager'
import { QueryState } from '@/components/shared/query-state'
import { Button } from '@/components/ui/button'
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from '@/components/ui/dialog'
import { strings } from '@/core/constants/strings'

const text = strings.imports

function ErrorList({ jobId }: { jobId: string }) {
  const { imports } = useDependencies()
  const [page, setPage] = useState(0)
  const result = useQuery({ queryKey: ['importErrors', jobId, page], queryFn: () => imports.errors(jobId, { page }), placeholderData: keepPreviousData })

  return (
    <QueryState query={result}>
      {(data) => (
        <>
          <DataTable
            rows={data.items}
            rowKey={(item) => item.row}
            columns={[
              { header: text.row, cell: (item) => item.row },
              { header: text.reason, cell: (item) => item.reason },
            ]}
          />
          <Pager result={data} onChange={setPage} />
        </>
      )}
    </QueryState>
  )
}

export function ErrorsDialog({ jobId }: { jobId: string }) {
  return (
    <Dialog>
      <DialogTrigger asChild>
        <Button variant="ghost" size="sm">
          {text.errors}
        </Button>
      </DialogTrigger>
      <DialogContent aria-describedby="">
        <DialogHeader>
          <DialogTitle>{text.errors}</DialogTitle>
        </DialogHeader>
        <ErrorList jobId={jobId} />
      </DialogContent>
    </Dialog>
  )
}
