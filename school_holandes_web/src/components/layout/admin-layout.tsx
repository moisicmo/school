import { useQueryClient } from '@tanstack/react-query'
import { Suspense } from 'react'
import { Navigate, Outlet } from 'react-router'
import { useDependencies } from '@/app/dependencies-context'
import { routes } from '@/app/routes'
import { AppSidebar } from '@/components/layout/app-sidebar'
import { QueryState } from '@/components/shared/query-state'
import { SidebarInset, SidebarProvider, SidebarTrigger } from '@/components/ui/sidebar'
import { SessionContext } from '@/features/auth/presentation/session'
import { profileKey, useProfile } from '@/features/auth/presentation/use-profile'

export function AdminLayout() {
  const { auth } = useDependencies()
  const queryClient = useQueryClient()
  const profile = useProfile()

  const logout = async () => {
    await auth.logout().catch(() => undefined)
    queryClient.setQueryData(profileKey, null)
    queryClient.removeQueries({ predicate: (query) => query.queryKey[0] !== profileKey[0] })
  }

  if (profile.error) {
    auth.discardSession()
    return <Navigate to={routes.login} replace />
  }

  return (
    <QueryState query={profile}>
      {(admin) =>
        admin ? (
          <SessionContext value={{ profile: admin, logout }}>
            <SidebarProvider>
              <AppSidebar />
              <SidebarInset className="min-w-0">
                <div className="p-2 md:hidden">
                  <SidebarTrigger />
                </div>
                <main className="mx-auto w-full max-w-6xl space-y-6 p-4 md:p-8">
                  <Suspense>
                    <Outlet />
                  </Suspense>
                </main>
              </SidebarInset>
            </SidebarProvider>
          </SessionContext>
        ) : (
          <Navigate to={routes.login} replace />
        )
      }
    </QueryState>
  )
}
