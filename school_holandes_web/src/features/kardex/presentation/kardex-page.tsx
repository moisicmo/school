import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { ArrowLeft } from 'lucide-react'
import { useState } from 'react'
import { Link, useParams } from 'react-router'
import { useDependencies } from '@/app/dependencies-context'
import { routes } from '@/app/routes'
import { OptionSelect } from '@/components/shared/option-select'
import { PageHeader } from '@/components/shared/page-header'
import { Pager } from '@/components/shared/pager'
import { QueryState } from '@/components/shared/query-state'
import { SectionCard } from '@/components/shared/section-card'
import { Button } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'
import { Checkbox } from '@/components/ui/checkbox'
import { Field, FieldLabel } from '@/components/ui/field'
import { strings } from '@/core/constants/strings'
import { incidentTypes, type IncidentType, type KardexFilters } from '../domain/entities'
import { ExportButton } from './export-button'
import { IncidentTable } from './incident-table'
import { useKardexPeriods } from './queries'

const text = strings.kardex
const typeOptions = incidentTypes.map((value) => ({ value, label: text.types[value] }))

export function KardexPage() {
  const code = Number(useParams().code)
  const { kardex, subjects } = useDependencies()
  const periods = useKardexPeriods()
  const [filters, setFilters] = useState<KardexFilters>({ includeVoided: true })
  const [page, setPage] = useState(0)
  const subjectList = useQuery({ queryKey: ['subjects'], queryFn: () => subjects.list() })
  const result = useQuery({ queryKey: ['kardex', code, filters, page], queryFn: () => kardex.find(code, filters, { page }), placeholderData: keepPreviousData })

  const apply = (change: Partial<KardexFilters>) => {
    setFilters((current) => ({ ...current, ...change }))
    setPage(0)
  }

  return (
    <>
      <Button asChild variant="ghost" size="sm">
        <Link to={routes.kardex}>
          <ArrowLeft />
          {text.back}
        </Link>
      </Button>
      <QueryState query={result}>
        {(data) => (
          <>
            <PageHeader
              title={data.student.fullName}
              description={`${data.student.section} · ${strings.students.code} ${data.student.code}`}
              actions={<ExportButton key={JSON.stringify(filters)} code={code} filters={filters} />}
            />
            <div className="grid grid-cols-2 gap-4 sm:grid-cols-3 lg:grid-cols-5">
              {incidentTypes.map((type) => (
                <Card key={type} className="shadow-card">
                  <CardContent>
                    <p className="text-2xl font-bold">{data.totals[type] ?? 0}</p>
                    <p className="text-sm text-muted-foreground">{text.types[type]}</p>
                  </CardContent>
                </Card>
              ))}
            </div>
            <SectionCard title={text.detail}>
              <div className="flex flex-wrap items-center gap-2">
                <OptionSelect
                  className="w-48"
                  label={text.period}
                  value={filters.periodId ?? ''}
                  emptyLabel={text.allPeriods}
                  options={periods.map((period) => ({ value: period.id, label: period.name }))}
                  onChange={(value) => apply({ periodId: value || undefined })}
                />
                <OptionSelect
                  className="w-48"
                  label={text.type}
                  value={filters.type ?? ''}
                  emptyLabel={text.allTypes}
                  options={typeOptions}
                  onChange={(value) => apply({ type: (value || undefined) as IncidentType | undefined })}
                />
                <OptionSelect
                  className="w-48"
                  label={text.subject}
                  value={filters.subjectId ?? ''}
                  emptyLabel={text.allSubjects}
                  options={(subjectList.data ?? []).map((subject) => ({ value: subject.id, label: subject.name }))}
                  onChange={(value) => apply({ subjectId: value || undefined })}
                />
                <Field orientation="horizontal" className="w-auto">
                  <Checkbox id="include-voided" checked={filters.includeVoided} onCheckedChange={(checked) => apply({ includeVoided: checked === true })} />
                  <FieldLabel htmlFor="include-voided">{text.includeVoided}</FieldLabel>
                </Field>
              </div>
              <IncidentTable incidents={data.incidents.items} />
              <Pager result={data.incidents} onChange={setPage} />
            </SectionCard>
          </>
        )}
      </QueryState>
    </>
  )
}
