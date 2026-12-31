import type { ReactNode } from 'react'
import { Badge } from '@/components/ui/badge'
import { cn } from '@/lib/utils'

const tones = {
  success: 'bg-success text-success-foreground',
  danger: 'bg-danger text-danger-foreground',
  warning: 'bg-warning text-warning-foreground',
  info: 'bg-info text-info-foreground',
  neutral: 'bg-neutral text-neutral-foreground',
}

export type Tone = keyof typeof tones

export function StatusBadge({ tone, children }: { tone: Tone; children: ReactNode }) {
  return <Badge className={cn('border-transparent', tones[tone])}>{children}</Badge>
}
