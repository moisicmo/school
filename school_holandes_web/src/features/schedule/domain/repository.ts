import type { ScheduleCell, TimeBlock } from './entities'

export interface ScheduleRepository {
  blocks(): Promise<TimeBlock[]>
  saveBlocks(blocks: TimeBlock[]): Promise<void>
  cells(sectionId: string): Promise<ScheduleCell[]>
  setCell(sectionId: string, day: number, blockId: string, subjectId: string): Promise<void>
  clearCell(sectionId: string, day: number, blockId: string): Promise<void>
}
