import { useQuery } from '@tanstack/react-query'
import { Plus } from 'lucide-react'
import { useState } from 'react'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { ConfirmButton } from '@/components/shared/confirm-button'
import { DataTable } from '@/components/shared/data-table'
import { FormDialog } from '@/components/shared/form/form-dialog'
import { OptionSelect } from '@/components/shared/option-select'
import { PageHeader } from '@/components/shared/page-header'
import { QueryState } from '@/components/shared/query-state'
import { SectionCard } from '@/components/shared/section-card'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import { useSectionPicker } from '@/features/courses/presentation/queries'
import { useAction } from '@/hooks/use-action'
import type { TimeBlock } from '../domain/entities'
import { ScheduleGrid } from './schedule-grid'

const text = strings.schedule

const blockSchema = z
  .object({ start: validators.required, end: validators.required })
  .refine((values) => values.end > values.start, { message: strings.errors.endAfterStart, path: ['end'] })

export function SchedulePage() {
  const { schedule } = useDependencies()
  const sections = useSectionPicker()
  const [selected, setSelected] = useState('')
  const section = sections.find((item) => item.value === selected) ?? sections[0]
  const blocks = useQuery({ queryKey: ['blocks'], queryFn: schedule.blocks })
  const removeBlock = useAction((input: { blocks: TimeBlock[]; id: string }) => schedule.removeBlock(input.blocks, input.id))

  return (
    <>
      <PageHeader
        title={text.title}
        description={text.description}
        actions={<OptionSelect className="w-64" label={strings.assignments.section} value={section?.value ?? ''} options={sections} onChange={setSelected} />}
      />
      <QueryState query={blocks}>
        {(items) => (
          <>
            {section && (
              <SectionCard title={section.label}>
                <ScheduleGrid sectionId={section.value} levelId={section.levelId} blocks={items} />
              </SectionCard>
            )}
            <SectionCard
              title={text.blocks}
              actions={
                <FormDialog
                  trigger={
                    <Button variant="outline" size="sm">
                      <Plus />
                      {text.addBlock}
                    </Button>
                  }
                  title={text.addBlock}
                  schema={blockSchema}
                  defaultValues={{ start: '', end: '' }}
                  fields={[
                    { name: 'start', label: text.start, type: 'time' },
                    { name: 'end', label: text.end, type: 'time' },
                  ]}
                  onSubmit={(block) => schedule.addBlock(items, block)}
                />
              }
            >
              <DataTable
                rows={items}
                rowKey={(block) => block.id!}
                columns={[
                  { header: text.block, cell: (block) => block.order },
                  { header: text.start, cell: (block) => block.start },
                  { header: text.end, cell: (block) => block.end },
                  {
                    header: strings.common.actions,
                    cell: (block) => (
                      <ConfirmButton title={strings.actions.remove} description={text.removeBlock} onConfirm={() => removeBlock.mutate({ blocks: items, id: block.id! })}>
                        {strings.actions.remove}
                      </ConfirmButton>
                    ),
                  },
                ]}
              />
            </SectionCard>
          </>
        )}
      </QueryState>
    </>
  )
}
