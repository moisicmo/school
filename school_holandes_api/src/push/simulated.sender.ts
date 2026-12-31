import { Logger } from '@nestjs/common'
import { PushSender, type PushContent } from './push-sender.js'

export class SimulatedSender extends PushSender {
  readonly isSimulated = true
  private readonly logger = new Logger(SimulatedSender.name)

  async send(tokens: string[], { title }: PushContent) {
    this.logger.log(`Envío simulado de "${title}" a ${tokens.length} dispositivo(s)`)
    return { sent: tokens.length, failed: 0, invalidTokens: [] }
  }
}
