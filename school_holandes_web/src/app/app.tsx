import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { RouterProvider } from 'react-router'
import { Toaster } from '@/components/ui/sonner'
import { TooltipProvider } from '@/components/ui/tooltip'
import { env } from '@/core/config/env'
import { createTokenStorage } from '@/core/storage/token-storage'
import { profileKey } from '@/features/auth/presentation/use-profile'
import { createDependencies } from './dependencies'
import { DependenciesContext } from './dependencies-context'
import { router } from './router'

const queryClient = new QueryClient({
  defaultOptions: { queries: { retry: false, refetchOnWindowFocus: false } },
})

const dependencies = createDependencies({
  baseUrl: env.apiBaseUrl,
  tokens: createTokenStorage(window.localStorage),
  onSessionExpired: () => queryClient.setQueryData(profileKey, null),
})

export function App() {
  return (
    <DependenciesContext value={dependencies}>
      <QueryClientProvider client={queryClient}>
        <TooltipProvider>
          <RouterProvider router={router} />
          <Toaster richColors position="top-right" />
        </TooltipProvider>
      </QueryClientProvider>
    </DependenciesContext>
  )
}
