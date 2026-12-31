export interface PushContent {
  title: string
  body: string
}

export interface PushResult {
  sent: number
  failed: number
  invalidTokens: string[]
}

export abstract class PushSender {
  abstract readonly isSimulated: boolean
  abstract send(tokens: string[], content: PushContent): Promise<PushResult>
}
