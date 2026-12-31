import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { Plus, X } from 'lucide-react'
import { useDependencies } from '@/app/dependencies-context'
import { ConfirmButton } from '@/components/shared/confirm-button'
import { DataTable } from '@/components/shared/data-table'
import { PageHeader } from '@/components/shared/page-header'
import { Pager } from '@/components/shared/pager'
import { QueryState } from '@/components/shared/query-state'
import { SearchInput } from '@/components/shared/search-input'
import { SectionCard } from '@/components/shared/section-card'
import { StatusBadge, type Tone } from '@/components/shared/status-badge'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { useAction } from '@/hooks/use-action'
import { useListQuery } from '@/hooks/use-list-query'
import type { AccountState } from '../domain/entities'
import { EditGuardianDialog, LinkChildDialog, NewGuardianDialog } from './guardian-dialogs'

const text = strings.guardians

const tones: Record<AccountState, Tone> = { PENDIENTE_ACTIVACION: 'warning', ACTIVO: 'success', INACTIVO: 'neutral' }

export function GuardiansPage() {
  const { guardians } = useDependencies()
  const list = useListQuery()
  const query = { page: list.page, search: list.search }
  const result = useQuery({ queryKey: ['guardians', query], queryFn: () => guardians.search(query), placeholderData: keepPreviousData })
  const unlink = useAction((input: { id: string; code: number }) => guardians.unlink(input.id, input.code))

  return (
    <>
      <PageHeader
        title={text.title}
        description={text.description}
        actions={
          <NewGuardianDialog
            trigger={
              <Button>
                <Plus />
                {text.add}
              </Button>
            }
          />
        }
      />
      <SectionCard>
        <SearchInput value={list.text} placeholder={text.searchPlaceholder} onChange={list.setText} />
        <QueryState query={result}>
          {(data) => (
            <>
              <DataTable
                rows={data.items}
                rowKey={(guardian) => guardian.id}
                columns={[
                  {
                    header: text.tutor,
                    cell: (guardian) => (
                      <>
                        <p className="font-medium">{`${guardian.lastNames}, ${guardian.firstNames}`}</p>
                        <p className="text-xs text-muted-foreground">{guardian.documentId}</p>
                      </>
                    ),
                  },
                  {
                    header: text.contact,
                    cell: (guardian) => (
                      <>
                        <p>{guardian.phone}</p>
                        <p className="text-xs text-muted-foreground">{guardian.email ?? '—'}</p>
                      </>
                    ),
                  },
                  {
                    header: text.children,
                    cell: (guardian) => (
                      <div className="flex flex-col items-start gap-1">
                        {guardian.children.length === 0 && <span className="text-muted-foreground">{text.noChildren}</span>}
                        {guardian.children.map((child) => (
                          <div key={child.code} className="flex items-center gap-1">
                            <span>{`${child.fullName} (${text.relationships[child.relationship]})`}</span>
                            <ConfirmButton
                              size="icon-sm"
                              aria-label={text.unlinkLabel(child.fullName)}
                              title={text.unlinkLabel(child.fullName)}
                              description={text.unlink(child.fullName)}
                              onConfirm={() => unlink.mutate({ id: guardian.id, code: child.code })}
                            >
                              <X />
                            </ConfirmButton>
                          </div>
                        ))}
                      </div>
                    ),
                  },
                  { header: text.account, cell: (guardian) => <StatusBadge tone={tones[guardian.accountState]}>{text.states[guardian.accountState]}</StatusBadge> },
                  {
                    header: strings.common.actions,
                    cell: (guardian) => (
                      <div className="flex gap-1">
                        <EditGuardianDialog
                          guardian={guardian}
                          trigger={
                            <Button variant="ghost" size="sm">
                              {strings.actions.edit}
                            </Button>
                          }
                        />
                        <LinkChildDialog
                          guardian={guardian}
                          trigger={
                            <Button variant="ghost" size="sm">
                              {text.link}
                            </Button>
                          }
                        />
                      </div>
                    ),
                  },
                ]}
              />
              <Pager result={data} onChange={list.setPage} />
            </>
          )}
        </QueryState>
      </SectionCard>
    </>
  )
}
