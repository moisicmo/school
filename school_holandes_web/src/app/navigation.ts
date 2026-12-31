import { BellRing, BookOpen, FolderClock, House, UserX, CalendarRange, Clock, FileSpreadsheet, GraduationCap, School, Settings, UserCog, Users, UsersRound, type LucideIcon } from 'lucide-react'
import { strings } from '@/core/constants/strings'
import type { Role } from '@/features/auth/domain/entities'
import { routes } from './routes'

interface NavGroup {
  label: string
  role: Role
  items: { path: string; label: string; icon: LucideIcon }[]
}

export const navigation: NavGroup[] = [
  {
    label: strings.nav.groupDirection,
    role: 'DIRECCION',
    items: [{ path: routes.kardex, label: strings.nav.kardex, icon: FolderClock }],
  },
  {
    label: strings.app.name,
    role: 'ADMINISTRATIVO',
    items: [{ path: routes.panel, label: strings.nav.dashboard, icon: House }],
  },
  {
    label: strings.nav.groupAcademic,
    role: 'ADMINISTRATIVO',
    items: [
      { path: routes.academicYears, label: strings.nav.academicYears, icon: CalendarRange },
      { path: routes.courses, label: strings.nav.courses, icon: School },
      { path: routes.subjects, label: strings.nav.subjects, icon: BookOpen },
      { path: routes.assignments, label: strings.nav.assignments, icon: UserCog },
      { path: routes.schedule, label: strings.nav.schedule, icon: Clock },
    ],
  },
  {
    label: strings.nav.groupPeople,
    role: 'ADMINISTRATIVO',
    items: [
      { path: routes.students, label: strings.nav.students, icon: GraduationCap },
      { path: routes.guardians, label: strings.nav.guardians, icon: UsersRound },
      { path: routes.users, label: strings.nav.users, icon: Users },
      { path: routes.deletionRequests, label: strings.nav.deletionRequests, icon: UserX },
    ],
  },
  {
    label: strings.nav.groupSystem,
    role: 'ADMINISTRATIVO',
    items: [
      { path: routes.imports, label: strings.nav.imports, icon: FileSpreadsheet },
      { path: routes.push, label: strings.nav.push, icon: BellRing },
      { path: routes.settings, label: strings.nav.settings, icon: Settings },
    ],
  },
]
