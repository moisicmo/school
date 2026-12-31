import type { Audience, PushInput, PushResult } from './entities'

export interface PushRepository {
  audience(): Promise<Audience>
  send(input: PushInput): Promise<PushResult>
}
