import { useQuery } from '@tanstack/react-query'
import { Plus } from 'lucide-react'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { ConfirmButton } from '@/components/shared/confirm-button'
import { DataTable } from '@/components/shared/data-table'
import { FormDialog } from '@/components/shared/form/form-dialog'
import type { FieldConfig } from '@/components/shared/form/form-fields'
import { PageHeader } from '@/components/shared/page-header'
import { QueryState } from '@/components/shared/query-state'
import { SectionCard } from '@/components/shared/section-card'
import { StatusBadge } from '@/components/shared/status-badge'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import { useLevels } from '@/features/courses/presentation/queries'
import { useAction } from '@/hooks/use-action'

const text = strings.subjects
const schema = z.object({ levelId: validators.required, name: validators.required })

export function SubjectsPage() {
  const { subjects } = useDependencies()
  const levels = useLevels()
  const list = useQuery({ queryKey: ['subjects'], queryFn: () => subjects.list() })
  const remove = useAction(subjects.remove)

  const fields: FieldConfig[] = [
    { name: 'name', label: strings.common.name },
    { name: 'levelId', label: text.level, type: 'select', options: (levels.data ?? []).map((level) => ({ value: level.id, label: level.name })) },
  ]

  return (
    <>
      <PageHeader
        title={text.title}
        description={text.description}
        actions={
          <FormDialog
            trigger={
              <Button>
                <Plus />
                {text.add}
              </Button>
            }
            title={text.add}
            schema={schema}
            defaultValues={{ name: '', levelId: '' }}
            fields={fields}
            onSubmit={(input) => subjects.save(input)}
          />
        }
      />
      <QueryState query={list}>
        {(items) =>
          (levels.data ?? []).map((level) => (
            <SectionCard key={level.id} title={level.name}>
              <DataTable
                rows={items.filter((subject) => subject.levelId === level.id)}
                rowKey={(subject) => subject.id}
                columns={[
                  { header: strings.common.name, cell: (subject) => subject.name },
                  {
                    header: strings.common.status,
                    cell: (subject) => <StatusBadge tone={subject.isActive ? 'success' : 'neutral'}>{subject.isActive ? text.active : text.inactive}</StatusBadge>,
                  },
                  {
                    header: strings.common.actions,
                    cell: (subject) => (
                      <div className="flex gap-1">
                        <FormDialog
                          trigger={
                            <Button variant="ghost" size="sm">
                              {strings.actions.edit}
                            </Button>
                          }
                          title={strings.actions.edit}
                          schema={schema}
                          defaultValues={subject}
                          fields={fields}
                          onSubmit={(input) => subjects.save(input, subject.id)}
                        />
                        {subject.isActive && (
                          <ConfirmButton title={strings.actions.delete} description={text.deleteConfirm(subject.name)} onConfirm={() => remove.mutate(subject.id)}>
                            {strings.actions.delete}
                          </ConfirmButton>
                        )}
                      </div>
                    ),
                  },
                ]}
              />
            </SectionCard>
          ))
        }
      </QueryState>
    </>
  )
}
