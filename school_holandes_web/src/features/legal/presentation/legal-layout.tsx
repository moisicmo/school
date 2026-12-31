import type { ReactNode } from 'react'
import { Link } from 'react-router'
import { routes } from '@/app/routes'
import crest from '@/assets/images/escudo.png'
import { PageHeader } from '@/components/shared/page-header'
import { strings } from '@/core/constants/strings'
import { LegalLinks } from './legal-links'

interface Props {
  title: string
  description: string
  children: ReactNode
}

export function LegalLayout({ title, description, children }: Props) {
  return (
    <div className="mx-auto min-h-svh max-w-3xl space-y-6 px-4 py-8">
      <Link to={routes.home} className="flex items-center gap-3 font-semibold">
        <img src={crest} alt={strings.app.logoAlt} className="size-12 object-contain" />
        {strings.legal.home}
      </Link>
      <PageHeader title={title} description={description} />
      <main className="space-y-6">{children}</main>
      <footer className="border-t pt-4 text-sm text-muted-foreground">
        <LegalLinks />
      </footer>
    </div>
  )
}
