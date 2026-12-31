import { env } from '@/core/config/env'
import { strings } from '@/core/constants/strings'

export function ContactEmail() {
  if (!env.privacyEmail) return <strong className="text-destructive">{strings.legal.pendingEmail}</strong>

  return (
    <a className="font-medium text-primary underline" href={`mailto:${env.privacyEmail}`}>
      {env.privacyEmail}
    </a>
  )
}
