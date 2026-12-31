import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { useState } from 'react'
import { useDependencies } from '@/app/dependencies-context'
import { DataTable } from '@/components/shared/data-table'
import { PageHeader } from '@/components/shared/page-header'
import { Pager } from '@/components/shared/pager'
import { QueryState } from '@/components/shared/query-state'
import { SectionCard } from '@/components/shared/section-card'
import { StatusBadge, type Tone } from '@/components/shared/status-badge'
import { strings } from '@/core/constants/strings'
import { formatDateTime } from '@/core/utils/date'
import type { ImportState } from '../domain/entities'
import { ErrorsDialog } from './errors-dialog'
import { UploadCard } from './upload-card'

const text = strings.imports
const tones: Record<ImportState, Tone> = { EN_PROCESO: 'info', TERMINADA: 'success', RECHAZADA: 'danger' }
const pollingInterval = 1500

export function ImportsPage() {
  const { imports } = useDependencies()
  const [page, setPage] = useState(0)
  const result = useQuery({
    queryKey: ['imports', page],
    queryFn: () => imports.list({ page }),
    placeholderData: keepPreviousData,
    refetchInterval: (query) => (query.state.data?.items.some((job) => job.state === 'EN_PROCESO') ? pollingInterval : false),
  })

  return (
    <>
      <PageHeader title={text.title} description={text.description} />
      <UploadCard />
      <SectionCard title={text.history}>
        <QueryState query={result}>
          {(data) => (
            <>
              <DataTable
                rows={data.items}
                rowKey={(job) => job.id}
                columns={[
                  { header: text.fileName, cell: (job) => job.fileName },
                  { header: text.typeColumn, cell: (job) => text.types[job.type] },
                  { header: text.startedAt, cell: (job) => formatDateTime(job.startedAt) },
                  {
                    header: strings.common.status,
                    cell: (job) => (
                      <>
                        <StatusBadge tone={tones[job.state]}>{text.states[job.state]}</StatusBadge>
                        {job.rejectionReason && <p className="text-xs text-danger-foreground">{job.rejectionReason}</p>}
                      </>
                    ),
                  },
                  { header: text.created, cell: (job) => job.created },
                  { header: text.updated, cell: (job) => job.updated },
                  { header: text.failed, cell: (job) => job.failed },
                  { header: strings.common.actions, cell: (job) => job.failed > 0 && <ErrorsDialog jobId={job.id} /> },
                ]}
              />
              <Pager result={data} onChange={setPage} />
            </>
          )}
        </QueryState>
      </SectionCard>
    </>
  )
}
