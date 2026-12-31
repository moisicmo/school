import type { ReactNode } from 'react'
import { Card, CardAction, CardContent, CardHeader, CardTitle } from '@/components/ui/card'

interface Props {
  title?: ReactNode
  actions?: ReactNode
  children: ReactNode
}

export function SectionCard({ title, actions, children }: Props) {
  return (
    <Card className="shadow-card">
      {(title || actions) && (
        <CardHeader className="flex flex-wrap items-center justify-between gap-2">
          <CardTitle className="flex items-center gap-2 text-lg font-semibold">{title}</CardTitle>
          {actions && <CardAction className="flex flex-wrap gap-2 self-center">{actions}</CardAction>}
        </CardHeader>
      )}
      <CardContent className="space-y-4">{children}</CardContent>
    </Card>
  )
}
