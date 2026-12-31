import { useQuery } from '@tanstack/react-query'
import { useDependencies } from '@/app/dependencies-context'
import { DataTable, type Column } from '@/components/shared/data-table'
import { OptionSelect } from '@/components/shared/option-select'
import { QueryState } from '@/components/shared/query-state'
import { strings } from '@/core/constants/strings'
import { useAction } from '@/hooks/use-action'
import type { TimeBlock } from '../domain/entities'

const text = strings.schedule

interface Props {
  sectionId: string
  levelId: string
  blocks: TimeBlock[]
}

export function ScheduleGrid({ sectionId, levelId, blocks }: Props) {
  const { schedule, subjects } = useDependencies()
  const cells = useQuery({ queryKey: ['cells', sectionId], queryFn: () => schedule.cells(sectionId) })
  const levelSubjects = useQuery({ queryKey: ['subjects', levelId], queryFn: () => subjects.list(levelId) })
  const setCell = useAction((input: { day: number; blockId: string; subjectId: string }) =>
    schedule.setCell(sectionId, input.day, input.blockId, input.subjectId),
  )
  const options = (levelSubjects.data ?? []).filter((subject) => subject.isActive).map((subject) => ({ value: subject.id, label: subject.name }))

  return (
    <QueryState query={cells}>
      {(items) => {
        const days: Column<TimeBlock>[] = text.days.map((name, index) => ({
          header: name,
          cell: (block) => {
            const day = index + 1
            const cell = items.find((item) => item.day === day && item.blockId === block.id)
            return (
              <div className="min-w-36 space-y-1">
                <OptionSelect
                  label={`${name} ${block.start}`}
                  value={cell?.subjectId ?? ''}
                  options={options}
                  emptyLabel={text.free}
                  onChange={(subjectId) => setCell.mutate({ day, blockId: block.id!, subjectId })}
                />
                <p className="truncate text-xs text-muted-foreground">{cell ? (cell.teacherName ?? strings.assignments.pending) : '\u00a0'}</p>
              </div>
            )
          },
        }))

        return (
          <DataTable
            rows={blocks}
            rowKey={(block) => block.id!}
            emptyMessage={text.noBlocks}
            columns={[{ header: text.block, cell: (block) => `${block.start} – ${block.end}` }, ...days]}
          />
        )
      }}
    </QueryState>
  )
}
