import { BellRing, CalendarClock, ClipboardCheck, FolderClock, Megaphone } from 'lucide-react'
import { Link } from 'react-router'
import { routes } from '@/app/routes'
import crest from '@/assets/images/escudo.png'
import { StatusBadge } from '@/components/shared/status-badge'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { strings } from '@/core/constants/strings'
import { useProfile } from '@/features/auth/presentation/use-profile'
import { LegalLinks } from '@/features/legal/presentation/legal-links'

const text = strings.landing

const features = [
  { ...text.features.attendance, icon: ClipboardCheck, isUpcoming: false },
  { ...text.features.notices, icon: BellRing, isUpcoming: false },
  { ...text.features.record, icon: FolderClock, isUpcoming: false },
  { ...text.features.communications, icon: Megaphone, isUpcoming: true },
  { ...text.features.interviews, icon: CalendarClock, isUpcoming: true },
]

const roles = Object.keys(text.roles) as (keyof typeof text.roles)[]

export function LandingPage() {
  const profile = useProfile()
  const access = profile.data ? { to: routes.panel, label: text.goToPanel } : { to: routes.login, label: text.enter }

  return (
    <div className="min-h-svh">
      <div className="bg-primary text-primary-foreground">
        <header className="mx-auto flex max-w-6xl items-center justify-between gap-4 p-4">
          <div className="flex items-center gap-3">
            <img src={crest} alt={strings.app.logoAlt} className="size-12 object-contain" />
            <div>
              <p className="font-bold">{strings.app.name}</p>
              <p className="text-xs text-sidebar-foreground">{strings.app.school}</p>
            </div>
          </div>
          <Button asChild variant="secondary">
            <Link to={access.to}>{access.label}</Link>
          </Button>
        </header>
        <section className="mx-auto flex max-w-3xl flex-col items-center gap-6 px-4 py-16 text-center md:py-24">
          <img src={crest} alt="" className="size-32 object-contain" />
          <h1 className="text-3xl font-bold text-balance md:text-5xl md:leading-tight">{text.title}</h1>
          <p className="text-lg text-balance text-sidebar-foreground">{text.description}</p>
          <Button asChild variant="secondary" size="lg">
            <Link to={access.to}>{access.label}</Link>
          </Button>
        </section>
      </div>
      <main className="mx-auto max-w-6xl space-y-16 px-4 py-16">
        <section className="space-y-6">
          <h2 className="text-center text-2xl font-bold">{text.featuresTitle}</h2>
          <ul className="flex flex-wrap justify-center gap-4">
            {features.map((feature) => (
              <li key={feature.title} className="w-full sm:w-80">
                <Card className="h-full shadow-card">
                  <CardHeader className="gap-2">
                    <div className="flex items-center justify-between">
                      <feature.icon className="size-10 rounded-lg bg-secondary p-2 text-secondary-foreground" />
                      {feature.isUpcoming && <StatusBadge tone="info">{text.soon}</StatusBadge>}
                    </div>
                    <CardTitle className="font-semibold">{feature.title}</CardTitle>
                    <CardDescription>{feature.description}</CardDescription>
                  </CardHeader>
                </Card>
              </li>
            ))}
          </ul>
        </section>
        <section className="space-y-6">
          <div className="space-y-1 text-center">
            <h2 className="text-2xl font-bold">{text.rolesTitle}</h2>
            <p className="text-muted-foreground">{text.rolesDescription}</p>
          </div>
          <Card className="shadow-card">
            <CardContent>
              <dl className="divide-y">
                {roles.map((role) => (
                  <div key={role} className="grid gap-1 py-3 sm:grid-cols-[14rem_1fr]">
                    <dt className="font-semibold">{strings.roles[role]}</dt>
                    <dd className="text-muted-foreground">{text.roles[role]}</dd>
                  </div>
                ))}
              </dl>
            </CardContent>
          </Card>
        </section>
      </main>
      <footer className="space-y-2 border-t p-6 text-center text-sm text-muted-foreground">
        <p>{strings.app.school}</p>
        <LegalLinks />
      </footer>
    </div>
  )
}
