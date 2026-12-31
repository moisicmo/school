import type { Assignment, AssignmentInput } from './entities'

export interface AssignmentRepository {
  current(sectionId: string): Promise<Assignment[]>
  create(input: AssignmentInput): Promise<void>
  close(id: string, endDate: string): Promise<void>
}
