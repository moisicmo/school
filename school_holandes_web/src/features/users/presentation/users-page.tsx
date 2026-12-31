import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { Plus } from 'lucide-react'
import { useState } from 'react'
import { toast } from 'sonner'
import { useDependencies } from '@/app/dependencies-context'
import { ConfirmButton } from '@/components/shared/confirm-button'
import { CredentialDialog } from '@/components/shared/credential-dialog'
import { DataTable } from '@/components/shared/data-table'
import { OptionSelect } from '@/components/shared/option-select'
import { PageHeader } from '@/components/shared/page-header'
import { Pager } from '@/components/shared/pager'
import { QueryState } from '@/components/shared/query-state'
import { SearchInput } from '@/components/shared/search-input'
import { SectionCard } from '@/components/shared/section-card'
import { StatusBadge } from '@/components/shared/status-badge'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import type { InitialCredential } from '@/core/domain/credential'
import { formatDateTime } from '@/core/utils/date'
import type { Role } from '@/features/auth/domain/entities'
import { useSession } from '@/features/auth/presentation/session'
import { useAction } from '@/hooks/use-action'
import { useListQuery } from '@/hooks/use-list-query'
import type { User } from '../domain/entities'
import { roleOptions, UserFormDialog } from './user-form-dialog'

const text = strings.users

export function UsersPage() {
  const { users } = useDependencies()
  const { profile } = useSession()
  const list = useListQuery()
  const [role, setRole] = useState('')
  const query = { page: list.page, search: list.search, role: (role || undefined) as Role | undefined }
  const result = useQuery({ queryKey: ['users', query], queryFn: () => users.search(query), placeholderData: keepPreviousData })
  const setActive = useAction((input: { id: string; active: boolean }) => users.setActive(input.id, input.active))
  const [credential, setCredential] = useState<InitialCredential | null>(null)
  const reset = useAction((user: User) => users.resetPassword(user.id, user.username), {
    success: '',
    onSuccess: (result) => (result ? setCredential(result) : toast.success(text.resetSent)),
  })

  return (
    <>
      <PageHeader
        title={text.title}
        description={text.description}
        actions={
          <UserFormDialog
            onCreated={setCredential}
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
        <div className="flex flex-wrap gap-2">
          <SearchInput value={list.text} placeholder={text.searchPlaceholder} onChange={list.setText} />
          <OptionSelect
            className="w-52"
            label={text.role}
            value={role}
            emptyLabel={strings.common.all}
            options={roleOptions}
            onChange={(value) => {
              setRole(value)
              list.setPage(0)
            }}
          />
        </div>
        <QueryState query={result}>
          {(data) => (
            <>
              <DataTable
                rows={data.items}
                rowKey={(user) => user.id}
                columns={[
                  {
                    header: text.username,
                    cell: (user) => (
                      <>
                        <p className="font-medium">{user.fullName}</p>
                        <p className="text-xs text-muted-foreground">@{user.username}</p>
                      </>
                    ),
                  },
                  { header: text.email, cell: (user) => user.email },
                  { header: text.role, cell: (user) => user.roles.map((item) => strings.roles[item]).join(', ') },
                  { header: text.lastLogin, cell: (user) => formatDateTime(user.lastLoginAt) },
                  {
                    header: strings.common.status,
                    cell: (user) =>
                      !user.isActive ? (
                        <StatusBadge tone="neutral">{text.inactive}</StatusBadge>
                      ) : user.isPending ? (
                        <StatusBadge tone="warning">{text.pending}</StatusBadge>
                      ) : (
                        <StatusBadge tone="success">{text.active}</StatusBadge>
                      ),
                  },
                  {
                    header: strings.common.actions,
                    cell: (user) => (
                      <div className="flex gap-1">
                        <UserFormDialog
                          user={user}
                          trigger={
                            <Button variant="ghost" size="sm">
                              {strings.actions.edit}
                            </Button>
                          }
                        />
                        <Button variant="ghost" size="sm" onClick={() => reset.mutate(user)}>
                          {text.reset}
                        </Button>
                        {!user.isActive ? (
                          <Button variant="ghost" size="sm" onClick={() => setActive.mutate({ id: user.id, active: true })}>
                            {text.activate}
                          </Button>
                        ) : (
                          user.id !== profile.id && (
                            <ConfirmButton title={text.deactivate} description={text.deactivateConfirm(user.fullName)} onConfirm={() => setActive.mutate({ id: user.id, active: false })}>
                              {text.deactivate}
                            </ConfirmButton>
                          )
                        )}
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
      <CredentialDialog credential={credential} onClose={() => setCredential(null)} />
    </>
  )
}
