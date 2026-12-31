import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { Plus } from 'lucide-react'
import { useState } from 'react'
import { useDependencies } from '@/app/dependencies-context'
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
import { useSectionOptions } from '@/features/courses/presentation/queries'
import { useListQuery } from '@/hooks/use-list-query'
import { ChangeCourseDialog, EditStudentDialog, HistoryDialog, NewStudentDialog, WithdrawDialog } from './student-dialogs'

const text = strings.students

function action(label: string) {
  return (
    <Button variant="ghost" size="sm">
      {label}
    </Button>
  )
}

export function StudentsPage() {
  const { students } = useDependencies()
  const sections = useSectionOptions()
  const list = useListQuery()
  const [sectionId, setSectionId] = useState('')
  const query = { page: list.page, search: list.search, sectionId: sectionId || undefined }
  const result = useQuery({ queryKey: ['students', query], queryFn: () => students.search(query), placeholderData: keepPreviousData })

  return (
    <>
      <PageHeader
        title={text.title}
        description={text.description}
        actions={
          <NewStudentDialog
            sections={sections}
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
            className="w-64"
            label={text.section}
            value={sectionId}
            emptyLabel={strings.common.all}
            options={sections}
            onChange={(value) => {
              setSectionId(value)
              list.setPage(0)
            }}
          />
        </div>
        <QueryState query={result}>
          {(data) => (
            <>
              <DataTable
                rows={data.items}
                rowKey={(student) => student.code}
                columns={[
                  { header: text.code, cell: (student) => student.code },
                  { header: strings.common.name, cell: (student) => <span className="font-medium">{`${student.lastNames}, ${student.firstNames}`}</span> },
                  { header: text.section, cell: (student) => student.enrollment?.sectionName ?? '—' },
                  {
                    header: strings.common.status,
                    cell: (student) => <StatusBadge tone={student.isActive ? 'success' : 'neutral'}>{student.isActive ? text.active : text.withdrawn}</StatusBadge>,
                  },
                  {
                    header: strings.common.actions,
                    cell: (student) => (
                      <div className="flex gap-1">
                        <EditStudentDialog student={student} trigger={action(strings.actions.edit)} />
                        <HistoryDialog student={student} trigger={action(text.viewHistory)} />
                        {student.isActive && (
                          <>
                            <ChangeCourseDialog student={student} sections={sections} trigger={action(text.changeCourse)} />
                            <WithdrawDialog student={student} trigger={action(text.withdraw)} />
                          </>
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
    </>
  )
}
