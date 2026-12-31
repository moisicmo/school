import { createBrowserRouter, Link } from 'react-router'
import { AdminLayout } from '@/components/layout/admin-layout'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { AcademicYearsPage } from '@/features/academic-years/presentation/academic-years-page'
import { AssignmentsPage } from '@/features/assignments/presentation/assignments-page'
import { LoginPage } from '@/features/auth/presentation/login-page'
import { RecoveryPage } from '@/features/auth/presentation/recovery-page'
import { ResetPage } from '@/features/auth/presentation/reset-page'
import { CoursesPage } from '@/features/courses/presentation/courses-page'
import { GuardiansPage } from '@/features/guardians/presentation/guardians-page'
import { ImportsPage } from '@/features/imports/presentation/imports-page'
import { DeletionRequestsPage } from '@/features/account-deletion/presentation/deletion-requests-page'
import { DeleteAccountPage } from '@/features/account-deletion/presentation/delete-account-page'
import { DashboardPage } from '@/features/dashboard/presentation/dashboard-page'
import { PrivacyPage } from '@/features/legal/presentation/privacy-page'
import { KardexPage } from '@/features/kardex/presentation/kardex-page'
import { StudentSearchPage } from '@/features/kardex/presentation/student-search-page'
import { LandingPage } from '@/features/landing/presentation/landing-page'
import { SchedulePage } from '@/features/schedule/presentation/schedule-page'
import { PushPage } from '@/features/push/presentation/push-page'
import { SettingsPage } from '@/features/settings/presentation/settings-page'
import { StudentsPage } from '@/features/students/presentation/students-page'
import { SubjectsPage } from '@/features/subjects/presentation/subjects-page'
import { UsersPage } from '@/features/users/presentation/users-page'
import { RequireRole } from './require-role'
import { routes } from './routes'

function NotFound() {
  return (
    <div className="flex min-h-svh flex-col items-center justify-center gap-4">
      <p>{strings.errors.notFound}</p>
      <Button asChild>
        <Link to={routes.home}>{strings.nav.home}</Link>
      </Button>
    </div>
  )
}

export const router = createBrowserRouter([
  { path: routes.home, element: <LandingPage /> },
  { path: routes.privacy, element: <PrivacyPage /> },
  { path: routes.deleteAccount, element: <DeleteAccountPage /> },
  { path: routes.login, element: <LoginPage /> },
  { path: routes.recovery, element: <RecoveryPage /> },
  { path: routes.reset, element: <ResetPage /> },
  {
    element: <AdminLayout />,
    children: [
      {
        element: <RequireRole role="ADMINISTRATIVO" />,
        children: [
          { path: routes.panel, element: <DashboardPage /> },
          { path: routes.deletionRequests, element: <DeletionRequestsPage /> },
          { path: routes.users, element: <UsersPage /> },
          { path: routes.academicYears, element: <AcademicYearsPage /> },
          { path: routes.courses, element: <CoursesPage /> },
          { path: routes.subjects, element: <SubjectsPage /> },
          { path: routes.assignments, element: <AssignmentsPage /> },
          { path: routes.schedule, element: <SchedulePage /> },
          { path: routes.students, element: <StudentsPage /> },
          { path: routes.guardians, element: <GuardiansPage /> },
          { path: routes.imports, element: <ImportsPage /> },
          { path: routes.push, element: <PushPage /> },
          { path: routes.settings, element: <SettingsPage /> },
        ],
      },
      {
        element: <RequireRole role="DIRECCION" />,
        children: [
          { path: routes.kardex, element: <StudentSearchPage /> },
          { path: routes.studentKardex, element: <KardexPage /> },
        ],
      },
    ],
  },
  { path: '*', element: <NotFound /> },
])
