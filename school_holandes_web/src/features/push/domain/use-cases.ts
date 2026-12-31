import type { PushInput } from './entities'
import type { PushRepository } from './repository'

export function createPushUseCases(repository: PushRepository) {
  return {
    audience: () => repository.audience(),
    send: (input: PushInput) => repository.send(input),
  }
}

export type PushUseCases = ReturnType<typeof createPushUseCases>
