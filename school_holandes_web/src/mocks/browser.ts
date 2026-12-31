import { setupWorker } from 'msw/browser'
import { handlers } from './handlers'

export function startMockWorker() {
  return setupWorker(...handlers).start({ onUnhandledFrame: 'bypass', quiet: true })
}
