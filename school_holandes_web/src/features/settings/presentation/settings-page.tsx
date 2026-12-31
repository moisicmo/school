import { useQuery } from '@tanstack/react-query'
import { useDependencies } from '@/app/dependencies-context'
import { PageHeader } from '@/components/shared/page-header'
import { QueryState } from '@/components/shared/query-state'
import { strings } from '@/core/constants/strings'
import { LinkCard } from './link-card'
import { LogoCard } from './logo-card'
import { SchoolCard } from './school-card'

const text = strings.settings

export function SettingsPage() {
  const { settings } = useDependencies()
  const school = useQuery({ queryKey: ['school'], queryFn: settings.school })
  const link = useQuery({ queryKey: ['externalLink'], queryFn: settings.externalLink })

  return (
    <>
      <PageHeader title={text.title} description={text.description} />
      <div className="grid items-start gap-6 lg:grid-cols-2">
        <QueryState query={school}>
          {(data) => (
            <div className="space-y-6">
              <SchoolCard school={data} />
              <LogoCard logoUrl={data.logoUrl} />
            </div>
          )}
        </QueryState>
        <QueryState query={link}>{(data) => <LinkCard key={data?.url ?? ''} link={data} />}</QueryState>
      </div>
    </>
  )
}
