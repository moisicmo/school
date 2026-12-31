import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { useState } from 'react'
import { generatePath, Link } from 'react-router'
import { useDependencies } from '@/app/dependencies-context'
import { routes } from '@/app/routes'
import { DataTable } from '@/components/shared/data-table'
import { OptionSelect } from '@/components/shared/option-select'
import { PageHeader } from '@/components/shared/page-header'
import { Pager } from '@/components/shared/pager'
import { QueryState } from '@/components/shared/query-state'
import { SearchInput } from '@/components/shared/search-input'
import { SectionCard } from '@/components/shared/section-card'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { useListQuery } from '@/hooks/use-list-query'
import { useKardexSections } from './queries'

const text = strings.kardex

export function StudentSearchPage() {
  const { students } = useDependencies()
  const sections = useKardexSections()
  const list = useListQuery()
  const [sectionId, setSectionId] = useState('')
  const query = { page: list.page, search: list.search, sectionId: sectionId || undefined }
  const result = useQuery({ queryKey: ['students', query], queryFn: () => students.search(query), placeholderData: keepPreviousData })

  return (
    <>
      <PageHeader title={text.title} description={text.description} />
      <SectionCard>
        <div className="flex flex-wrap gap-2">
          <SearchInput value={list.text} placeholder={strings.students.searchPlaceholder} onChange={list.setText} />
          <OptionSelect
            className="w-64"
            label={strings.students.section}
            value={sectionId}
            emptyLabel={strings.common.all}
            options={(sections.data ?? []).map((section) => ({ value: section.id, label: section.fullName }))}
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
                  { header: strings.students.code, cell: (student) => student.code },
                  { header: strings.common.name, cell: (student) => `${student.lastNames}, ${student.firstNames}` },
                  { header: strings.students.section, cell: (student) => student.enrollment?.sectionName ?? '—' },
                  {
                    header: strings.common.actions,
                    cell: (student) => (
                      <Button asChild variant="ghost" size="sm">
                        <Link to={generatePath(routes.studentKardex, { code: String(student.code) })}>{text.view}</Link>
                      </Button>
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
