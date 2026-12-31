import { useQuery } from '@tanstack/react-query'
import { Send } from 'lucide-react'
import { useState } from 'react'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { DataTable } from '@/components/shared/data-table'
import { FormDialog } from '@/components/shared/form/form-dialog'
import { PageHeader } from '@/components/shared/page-header'
import { QueryState } from '@/components/shared/query-state'
import { SectionCard } from '@/components/shared/section-card'
import { Button } from '@/components/ui/button'
import { env } from '@/core/config/env'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import type { Role } from '@/features/auth/domain/entities'
import type { PushResult, Recipient } from '../domain/entities'

const text = strings.push
const everyone = 'all'
const rolePrefix = 'role:'
const userPrefix = 'user:'

const schema = z.object({ title: validators.required, message: validators.required, target: validators.required })

function targetOptions(recipients: Recipient[]) {
  const roles = [...new Set(recipients.flatMap((user) => user.roles))]
  return [
    { value: everyone, label: text.everyone },
    ...roles.map((role) => ({ value: `${rolePrefix}${role}`, label: strings.roles[role] })),
    ...recipients.map((user) => ({ value: `${userPrefix}${user.id}`, label: user.fullName })),
  ]
}

const toTarget = (value: string) => ({
  role: value.startsWith(rolePrefix) ? (value.slice(rolePrefix.length) as Role) : undefined,
  userId: value.startsWith(userPrefix) ? value.slice(userPrefix.length) : undefined,
})

export function PushPage() {
  if (!env.hasPushBackend) {
    return (
      <>
        <PageHeader title={text.title} description={text.description} />
        <SectionCard>
          <p className="text-sm text-muted-foreground">{text.unavailable}</p>
        </SectionCard>
      </>
    )
  }
  return <PushPanel />
}

function PushPanel() {
  const { push } = useDependencies()
  const [result, setResult] = useState<PushResult | null>(null)
  const audience = useQuery({ queryKey: ['pushAudience'], queryFn: push.audience })

  return (
    <QueryState query={audience}>
      {({ isSimulated, recipients }) => (
        <>
          <PageHeader
            title={text.title}
            description={text.description}
            actions={
              <FormDialog
                trigger={
                  <Button disabled={recipients.length === 0}>
                    <Send />
                    {text.add}
                  </Button>
                }
                title={text.add}
                schema={schema}
                defaultValues={{ title: '', message: '', target: everyone }}
                fields={[
                  { name: 'title', label: text.subject },
                  { name: 'message', label: text.message, type: 'textarea' },
                  { name: 'target', label: text.target, type: 'select', options: targetOptions(recipients) },
                ]}
                submitLabel={text.send}
                successMessage={text.sent}
                onSubmit={async ({ title, message, target }) => setResult(await push.send({ title, message, ...toTarget(target) }))}
              />
            }
          />
          {isSimulated && <p className="rounded-lg bg-muted p-3 text-sm">{text.simulated}</p>}
          {result && <p className="text-sm font-medium">{text.result(result.sent, result.failed)}</p>}
          <SectionCard title={text.registered}>
            <DataTable
              rows={recipients}
              rowKey={(user) => user.id}
              emptyMessage={text.empty}
              columns={[
                { header: text.name, cell: (user) => user.fullName },
                { header: text.roles, cell: (user) => user.roles.map((role) => strings.roles[role]).join(', ') },
                { header: text.devices, cell: (user) => user.devices },
              ]}
            />
          </SectionCard>
        </>
      )}
    </QueryState>
  )
}
