import type { TimeBlock } from './entities'
import type { ScheduleRepository } from './repository'

const sortByStart = (blocks: TimeBlock[]) => [...blocks].sort((a, b) => a.start.localeCompare(b.start)).map((block, index) => ({ ...block, order: index + 1 }))

export function createScheduleUseCases(repository: ScheduleRepository) {
  return {
    blocks: async () => sortByStart(await repository.blocks()),
    addBlock: (blocks: TimeBlock[], block: Pick<TimeBlock, 'start' | 'end'>) => repository.saveBlocks(sortByStart([...blocks, { ...block, order: 0 }])),
    removeBlock: (blocks: TimeBlock[], id: string) => repository.saveBlocks(sortByStart(blocks.filter((block) => block.id !== id))),
    cells: (sectionId: string) => repository.cells(sectionId),
    setCell: (sectionId: string, day: number, blockId: string, subjectId: string) =>
      subjectId ? repository.setCell(sectionId, day, blockId, subjectId) : repository.clearCell(sectionId, day, blockId),
  }
}

export type ScheduleUseCases = ReturnType<typeof createScheduleUseCases>
