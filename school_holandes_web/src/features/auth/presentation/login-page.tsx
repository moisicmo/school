import { useMutation, useQueryClient } from '@tanstack/react-query'
import { Link, Navigate } from 'react-router'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { routes } from '@/app/routes'
import { FormError } from '@/components/shared/form/form-error'
import { FormFields } from '@/components/shared/form/form-fields'
import { useZodForm } from '@/components/shared/form/use-zod-form'
import { Button } from '@/components/ui/button'
import { Spinner } from '@/components/ui/spinner'
import { apiErrorCodes } from '@/core/constants/api'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import { ApiError } from '@/core/network/api-error'
import { toOpenSession, type OpenSessionDto } from '../data/models'
import type { Credentials } from '../domain/entities'
import { ActivationForm } from './activation-form'
import { AuthCard } from './auth-card'
import { DeviceLimitDialog } from './device-limit-dialog'
import { profileKey, useProfile } from './use-profile'

const schema = z.object({ username: validators.required, password: validators.required })

export function LoginPage() {
  const { auth } = useDependencies()
  const queryClient = useQueryClient()
  const profile = useProfile()
  const form = useZodForm(schema, { username: '', password: '' })
  const login = useMutation({
    mutationFn: (credentials: Credentials) => auth.login(credentials),
    onSuccess: (result) => queryClient.setQueryData(profileKey, result.profile),
  })

  if (profile.data) return <Navigate to={routes.panel} replace />
  if (login.data?.requiresActivation) return <ActivationForm onActivated={(admin) => queryClient.setQueryData(profileKey, admin)} />

  const limit = login.error instanceof ApiError && login.error.code === apiErrorCodes.deviceLimit ? login.error : null
  const openSessions = (limit?.problem.sesionesAbiertas ?? []) as OpenSessionDto[]

  return (
    <AuthCard title={strings.auth.title} description={strings.auth.subtitle}>
      <form className="space-y-4" noValidate onSubmit={form.handleSubmit((values) => login.mutate(values))}>
        <FormFields
          control={form.control}
          fields={[
            { name: 'username', label: strings.auth.username, autoComplete: 'username' },
            { name: 'password', label: strings.auth.password, type: 'password', autoComplete: 'current-password' },
          ]}
        />
        <FormError error={limit ? null : login.error} />
        <Button type="submit" size="lg" className="w-full" disabled={login.isPending}>
          {login.isPending && <Spinner />}
          {strings.auth.submit}
        </Button>
      </form>
      <Button asChild variant="link" className="w-full">
        <Link to={routes.recovery}>{strings.auth.forgot}</Link>
      </Button>
      {limit && (
        <DeviceLimitDialog
          sessions={openSessions.map(toOpenSession)}
          onCancel={login.reset}
          onSelect={(closeSessionId) => login.mutate({ ...form.getValues(), closeSessionId })}
        />
      )}
    </AuthCard>
  )
}
