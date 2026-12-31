import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { useState } from 'react'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { ConfirmButton } from '@/components/shared/confirm-button'
import { DataTable } from '@/components/shared/data-table'
import { FormDialog } from '@/components/shared/form/form-dialog'
import { PageHeader } from '@/components/shared/page-header'
import { Pager } from '@/components/shared/pager'
import { QueryState } from '@/components/shared/query-state'
import { SectionCard } from '@/components/shared/section-card'
import { StatusBadge } from '@/components/shared/status-badge'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { formatDateTime } from '@/core/utils/date'
import { validators } from '@/core/utils/validators'
import { useAction } from '@/hooks/use-action'
import type { DeletionRequest } from '../domain/entities'
import { orphanedChildren } from '../domain/use-cases'

const text = strings.deletionRequests
const rejectSchema = z.object({ reason: validators.required })

function approvalMessage(request: DeletionRequest) {
  const names = orphanedChildren(request).map((child) => child.fullName)
  return names.length ? `${text.orphanWarning(names.join(', '))} ${text.approveWarning}` : text.approveWarning
}

export function DeletionRequestsPage() {
  const { deletion } = useDependencies()
  const [page, setPage] = useState(0)
  const result = useQuery({ queryKey: ['deletions', page], queryFn: () => deletion.pending({ page }), placeholderData: keepPreviousData })
  const approve = useAction(deletion.approve)

  return (
    <>
      <PageHeader title={text.title} description={text.description} />
      <SectionCard>
        <QueryState query={result}>
          {(data) => (
            <>
              <DataTable
                rows={data.items}
                rowKey={(request) => request.id}
                columns={[
                  {
                    header: text.tutor,
                    cell: (request) => (
                      <>
                        <p className="font-medium">{request.guardianName}</p>
                        <p className="text-xs text-muted-foreground">{request.documentId}</p>
                      </>
                    ),
                  },
                  {
                    header: text.children,
                    cell: (request) =>
                      request.children.map((child) => (
                        <p key={child.code} className="flex items-center gap-2">
                          {child.fullName}
                          {child.otherActiveGuardians === 0 && <StatusBadge tone="warning">{text.orphan}</StatusBadge>}
                        </p>
                      )),
                  },
                  { header: text.reason, cell: (request) => request.reason ?? '—' },
                  { header: text.requestedAt, cell: (request) => formatDateTime(request.requestedAt) },
                  {
                    header: strings.common.actions,
                    cell: (request) => (
                      <div className="flex gap-1">
                        <ConfirmButton title={text.approve} description={approvalMessage(request)} onConfirm={() => approve.mutate(request)}>
                          {text.approve}
                        </ConfirmButton>
                        <FormDialog
                          trigger={
                            <Button variant="ghost" size="sm">
                              {text.reject}
                            </Button>
                          }
                          title={text.reject}
                          schema={rejectSchema}
                          defaultValues={{ reason: '' }}
                          fields={[{ name: 'reason', label: text.rejectReason, type: 'textarea' }]}
                          onSubmit={({ reason }) => deletion.reject(request.id, reason)}
                        />
                      </div>
                    ),
                  },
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
