import { useQuery } from '@tanstack/react-query'
import { useState } from 'react'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { DataTable } from '@/components/shared/data-table'
import { FormDialog } from '@/components/shared/form/form-dialog'
import { OptionSelect } from '@/components/shared/option-select'
import { PageHeader } from '@/components/shared/page-header'
import { QueryState } from '@/components/shared/query-state'
import { SectionCard } from '@/components/shared/section-card'
import { StatusBadge } from '@/components/shared/status-badge'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { formatDate, today } from '@/core/utils/date'
import { validators } from '@/core/utils/validators'
import { useSectionPicker } from '@/features/courses/presentation/queries'

const text = strings.assignments
const assignSchema = z.object({ teacherId: validators.required, startDate: validators.required })
const closeSchema = z.object({ endDate: validators.required })

export function AssignmentsPage() {
  const { assignments, subjects, users } = useDependencies()
  const sections = useSectionPicker()
  const [selected, setSelected] = useState('')
  const section = sections.find((item) => item.value === selected) ?? sections[0]

  const teachers = useQuery({ queryKey: ['teachers'], queryFn: users.activeTeachers })
  const rows = useQuery({
    queryKey: ['assignments', section?.value],
    enabled: !!section,
    queryFn: async () => {
      const [levelSubjects, current] = await Promise.all([subjects.list(section.levelId), assignments.current(section.value)])
      return levelSubjects.filter((subject) => subject.isActive).map((subject) => ({ subject, assignment: current.find((item) => item.subjectId === subject.id) }))
    },
  })

  return (
    <>
      <PageHeader
        title={text.title}
        description={text.description}
        actions={<OptionSelect className="w-64" label={text.section} value={section?.value ?? ''} options={sections} onChange={setSelected} />}
      />
      {section && (
        <QueryState query={rows}>
          {(items) => (
            <SectionCard title={section.label}>
              <DataTable
                rows={items}
                rowKey={(row) => row.subject.id}
                columns={[
                  { header: text.subject, cell: (row) => row.subject.name },
                  { header: text.teacher, cell: (row) => row.assignment?.teacherName ?? <StatusBadge tone="warning">{text.pending}</StatusBadge> },
                  { header: text.since, cell: (row) => formatDate(row.assignment?.startDate) },
                  {
                    header: strings.common.actions,
                    cell: ({ subject, assignment }) => (
                      <div className="flex gap-1">
                        <FormDialog
                          trigger={
                            <Button variant="ghost" size="sm">
                              {assignment ? text.change : text.assign}
                            </Button>
                          }
                          title={`${subject.name} · ${section.label}`}
                          schema={assignSchema}
                          defaultValues={{ teacherId: assignment?.teacherId ?? '', startDate: today() }}
                          fields={[
                            { name: 'teacherId', label: text.teacher, type: 'select', options: (teachers.data ?? []).map((user) => ({ value: user.id, label: user.fullName })) },
                            { name: 'startDate', label: text.since, type: 'date' },
                          ]}
                          onSubmit={(input) => assignments.assign({ ...input, sectionId: section.value, subjectId: subject.id }, assignment?.id)}
                        />
                        {assignment && (
                          <FormDialog
                            trigger={
                              <Button variant="ghost" size="sm">
                                {text.finish}
                              </Button>
                            }
                            title={text.finish}
                            schema={closeSchema}
                            defaultValues={{ endDate: today() }}
                            fields={[{ name: 'endDate', label: text.finishDate, type: 'date' }]}
                            onSubmit={({ endDate }) => assignments.close(assignment.id, endDate)}
                          />
                        )}
                      </div>
                    ),
                  },
                ]}
              />
            </SectionCard>
          )}
        </QueryState>
      )}
    </>
  )
}
