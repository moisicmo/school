import { useState } from 'react'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { FormDialog } from '@/components/shared/form/form-dialog'
import type { FieldConfig } from '@/components/shared/form/form-fields'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import type { AcademicYear } from '../domain/entities'

const text = strings.academicYears
const slots = [1, 2, 3]

const schema = z.record(z.string(), validators.optional).refine(
  (values) => slots.some((order) => values[`name${order}`] && values[`start${order}`] && values[`end${order}`]),
  { message: text.periodsRequired, path: ['name1'] },
)

const fields: FieldConfig[] = slots.flatMap((order) => [
  { name: `name${order}`, label: text.period(order) },
  { name: `start${order}`, label: text.start, type: 'date' as const },
  { name: `end${order}`, label: text.end, type: 'date' as const },
])

export function PeriodsDialog({ year }: { year: AcademicYear }) {
  const { academicYears } = useDependencies()
  const [defaults] = useState(() =>
    Object.fromEntries(
      slots.flatMap((order) => {
        const period = year.periods.find((item) => item.order === order)
        return [
          [`name${order}`, period?.name ?? ''],
          [`start${order}`, period?.startDate ?? ''],
          [`end${order}`, period?.endDate ?? ''],
        ]
      }),
    ),
  )

  return (
    <FormDialog
      trigger={
        <Button variant="outline" size="sm">
          {text.editPeriods}
        </Button>
      }
      title={text.periods}
      description={text.periodsHint}
      schema={schema}
      defaultValues={defaults}
      fields={fields}
      onSubmit={(values) =>
        academicYears.savePeriods(
          year.id,
          slots
            .filter((order) => values[`name${order}`])
            .map((order) => ({ order, name: values[`name${order}`], startDate: values[`start${order}`], endDate: values[`end${order}`] })),
        )
      }
    />
  )
}
