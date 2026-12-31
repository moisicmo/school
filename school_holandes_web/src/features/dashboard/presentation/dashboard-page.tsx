import { useQuery } from '@tanstack/react-query'
import { GraduationCap, School, Users, UsersRound, UserX, type LucideIcon } from 'lucide-react'
import { Link } from 'react-router'
import { useDependencies } from '@/app/dependencies-context'
import { routes } from '@/app/routes'
import { PageHeader } from '@/components/shared/page-header'
import { Card, CardContent } from '@/components/ui/card'
import { Skeleton } from '@/components/ui/skeleton'
import { strings } from '@/core/constants/strings'
import { useCurrentAcademicYear } from '@/features/academic-years/presentation/queries'
import { useSession } from '@/features/auth/presentation/session'
import { useSectionOptions } from '@/features/courses/presentation/queries'

const text = strings.dashboard
const countOnly = { page: 0, size: 1 }

interface StatProps {
  label: string
  value: number | string | undefined
  path: string
  icon: LucideIcon
}

function Stat({ label, value, path, icon: Icon }: StatProps) {
  return (
    <Link to={path} className="rounded-xl outline-ring focus-visible:outline-2">
      <Card className="h-full shadow-card transition-colors hover:bg-accent">
        <CardContent className="flex items-center gap-4">
          <Icon className="size-12 rounded-lg bg-secondary p-3 text-secondary-foreground" />
          <div>
            <div className="text-2xl font-bold">{value ?? <Skeleton className="h-8 w-12" />}</div>
            <p className="text-sm text-muted-foreground">{label}</p>
          </div>
        </CardContent>
      </Card>
    </Link>
  )
}

export function DashboardPage() {
  const { students, guardians, users, deletion } = useDependencies()
  const { profile } = useSession()
  const year = useCurrentAcademicYear()
  const sections = useSectionOptions()

  const studentCount = useQuery({ queryKey: ['students', 'count'], queryFn: () => students.search({ ...countOnly, state: 'ACTIVO' }) })
  const guardianCount = useQuery({ queryKey: ['guardians', 'count'], queryFn: () => guardians.search(countOnly) })
  const staffCount = useQuery({ queryKey: ['users', 'count'], queryFn: () => users.search(countOnly) })
  const deletionCount = useQuery({ queryKey: ['deletions', 'count'], queryFn: () => deletion.pending(countOnly) })

  return (
    <>
      <PageHeader title={text.title} description={text.greeting(profile.fullName)} />
      <p className="font-semibold">
        {year.data ? `${text.currentYear}: ${year.data.year}` : year.data === null ? text.noYear : null}
      </p>
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        <Stat label={text.students} value={studentCount.data?.total} path={routes.students} icon={GraduationCap} />
        <Stat label={text.guardians} value={guardianCount.data?.total} path={routes.guardians} icon={UsersRound} />
        <Stat label={text.sections} value={sections.length} path={routes.courses} icon={School} />
        <Stat label={text.staff} value={staffCount.data?.total} path={routes.users} icon={Users} />
        <Stat label={text.deletionRequests} value={deletionCount.data?.total} path={routes.deletionRequests} icon={UserX} />
      </div>
    </>
  )
}
