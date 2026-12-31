import { cert, initializeApp } from 'firebase-admin/app'
import { getMessaging } from 'firebase-admin/messaging'
import { PushSender, type PushContent } from './push-sender.js'

const tokenPrefix = 'fcm:'
const batchSize = 500
const invalidCodes = ['messaging/registration-token-not-registered', 'messaging/invalid-registration-token']

export class FirebaseSender extends PushSender {
  readonly isSimulated = false
  private readonly messaging

  constructor(serviceAccountPath: string) {
    super()
    this.messaging = getMessaging(initializeApp({ credential: cert(serviceAccountPath) }))
  }

  async send(tokens: string[], { title, body }: PushContent) {
    const result = { sent: 0, failed: 0, invalidTokens: [] as string[] }

    for (let start = 0; start < tokens.length; start += batchSize) {
      const batch = tokens.slice(start, start + batchSize)
      const response = await this.messaging.sendEachForMulticast({
        tokens: batch.map((token) => token.replace(tokenPrefix, '')),
        notification: { title, body },
        android: { priority: 'high' },
      })
      result.sent += response.successCount
      result.failed += response.failureCount
      response.responses.forEach((item, index) => {
        if (item.error && invalidCodes.includes(item.error.code)) result.invalidTokens.push(batch[index])
      })
    }
    return result
  }
}
