import type { ReactNode } from 'react'
import crest from '@/assets/images/escudo.png'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { strings } from '@/core/constants/strings'

interface Props {
  title: string
  description?: string
  children: ReactNode
}

export function AuthCard({ title, description, children }: Props) {
  return (
    <main className="flex min-h-svh flex-col items-center justify-center gap-6 bg-primary p-4">
      <div className="flex flex-col items-center gap-2 text-center text-primary-foreground">
        <img src={crest} alt={strings.app.logoAlt} className="size-28 object-contain" />
        <p className="text-xl font-bold">{strings.app.name}</p>
        <p className="text-sm text-sidebar-foreground">{strings.app.school}</p>
      </div>
      <Card className="w-full max-w-sm shadow-card">
        <CardHeader>
          <CardTitle className="text-xl font-semibold">{title}</CardTitle>
          {description && <CardDescription>{description}</CardDescription>}
        </CardHeader>
        <CardContent className="space-y-4">{children}</CardContent>
      </Card>
    </main>
  )
}
