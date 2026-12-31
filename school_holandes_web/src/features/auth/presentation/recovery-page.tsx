import { useMutation } from '@tanstack/react-query'
import { Link } from 'react-router'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { routes } from '@/app/routes'
import { FormError } from '@/components/shared/form/form-error'
import { FormFields } from '@/components/shared/form/form-fields'
import { useZodForm } from '@/components/shared/form/use-zod-form'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import { AuthCard } from './auth-card'

const schema = z.object({ email: validators.email })

export function RecoveryPage() {
  const { auth } = useDependencies()
  const form = useZodForm(schema, { email: '' })
  const request = useMutation({ mutationFn: auth.requestRecovery })

  return (
    <AuthCard title={strings.auth.recoveryTitle} description={strings.auth.recoverySubtitle}>
      {request.isSuccess ? (
        <Alert>
          <AlertDescription>{strings.auth.recoverySent}</AlertDescription>
        </Alert>
      ) : (
        <form className="space-y-4" noValidate onSubmit={form.handleSubmit(({ email }) => request.mutate(email))}>
          <FormFields control={form.control} fields={[{ name: 'email', label: strings.auth.email, type: 'email', autoComplete: 'email' }]} />
          <FormError error={request.error} />
          <Button type="submit" size="lg" className="w-full" disabled={request.isPending}>
            {strings.auth.recoverySubmit}
          </Button>
        </form>
      )}
      <Button asChild variant="link" className="w-full">
        <Link to={routes.login}>{strings.auth.back}</Link>
      </Button>
    </AuthCard>
  )
}
