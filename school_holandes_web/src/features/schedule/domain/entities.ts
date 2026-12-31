export interface TimeBlock {
  id?: string
  order: number
  start: string
  end: string
}

export interface ScheduleCell {
  day: number
  blockId: string
  subjectId: string
  teacherName?: string | null
}
