import { Plus } from 'lucide-react'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { ConfirmButton } from '@/components/shared/confirm-button'
import { DataTable } from '@/components/shared/data-table'
import { FormDialog } from '@/components/shared/form/form-dialog'
import { PageHeader } from '@/components/shared/page-header'
import { QueryState } from '@/components/shared/query-state'
import { SectionCard } from '@/components/shared/section-card'
import { StatusBadge, type Tone } from '@/components/shared/status-badge'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { formatDate } from '@/core/utils/date'
import { validators } from '@/core/utils/validators'
import { useAction } from '@/hooks/use-action'
import type { AcademicYearState } from '../domain/entities'
import { PeriodsDialog } from './periods-dialog'
import { useAcademicYears } from './queries'

const text = strings.academicYears

const tones: Record<AcademicYearState, Tone> = { BORRADOR: 'warning', VIGENTE: 'success', CERRADA: 'neutral' }

const schema = z
  .object({ year: validators.positiveInteger, startDate: validators.required, endDate: validators.required })
  .refine((values) => values.endDate > values.startDate, { message: strings.errors.endAfterStart, path: ['endDate'] })

export function AcademicYearsPage() {
  const { academicYears } = useDependencies()
  const years = useAcademicYears()
  const activate = useAction(academicYears.activate)
  const close = useAction(academicYears.close)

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
            defaultValues={{ year: new Date().getFullYear() + 1, startDate: '', endDate: '' }}
            fields={[
              { name: 'year', label: text.year, type: 'number' },
              { name: 'startDate', label: text.start, type: 'date' },
              { name: 'endDate', label: text.end, type: 'date' },
            ]}
            onSubmit={academicYears.create}
          />
        }
      />
      <QueryState query={years}>
        {(items) =>
          items.map((year) => (
            <SectionCard
              key={year.id}
              title={
                <>
                  {text.heading(year.year)}
                  <StatusBadge tone={tones[year.state]}>{text.states[year.state]}</StatusBadge>
                </>
              }
              actions={
                year.state !== 'CERRADA' && (
                  <>
                    <PeriodsDialog year={year} />
                    {year.state === 'VIGENTE' ? (
                      <ConfirmButton variant="outline" title={text.closeYear} description={text.closeConfirm} onConfirm={() => close.mutate(year.id)}>
                        {text.closeYear}
                      </ConfirmButton>
                    ) : (
                      <Button size="sm" onClick={() => activate.mutate(year.id)}>
                        {text.activate}
                      </Button>
                    )}
                  </>
                )
              }
            >
              <p className="text-sm text-muted-foreground">{text.range(formatDate(year.startDate), formatDate(year.endDate))}</p>
              <DataTable
                rows={year.periods}
                rowKey={(period) => period.order}
                columns={[
                  { header: text.periods, cell: (period) => period.name },
                  { header: text.start, cell: (period) => formatDate(period.startDate) },
                  { header: text.end, cell: (period) => formatDate(period.endDate) },
                ]}
              />
            </SectionCard>
          ))
        }
      </QueryState>
    </>
  )
}
