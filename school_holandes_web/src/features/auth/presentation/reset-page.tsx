import { useMutation } from '@tanstack/react-query'
import { Link, useSearchParams } from 'react-router'
import { useDependencies } from '@/app/dependencies-context'
import { routes } from '@/app/routes'
import { FormError } from '@/components/shared/form/form-error'
import { FormFields } from '@/components/shared/form/form-fields'
import { useZodForm } from '@/components/shared/form/use-zod-form'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { AuthCard } from './auth-card'
import { newPasswordFields, resetSchema } from './password-schema'

export function ResetPage() {
  const { auth } = useDependencies()
  const [params] = useSearchParams()
  const form = useZodForm(resetSchema, { newPassword: '', repeatPassword: '' })
  const confirm = useMutation({ mutationFn: (password: string) => auth.confirmRecovery(params.get('token') ?? '', password) })

  return (
    <AuthCard title={strings.auth.resetTitle}>
      {confirm.isSuccess ? (
        <Alert>
          <AlertDescription>{strings.auth.resetDone}</AlertDescription>
        </Alert>
      ) : (
        <form className="space-y-4" noValidate onSubmit={form.handleSubmit(({ newPassword }) => confirm.mutate(newPassword))}>
          <FormFields control={form.control} fields={newPasswordFields} />
          <FormError error={confirm.error} />
          <Button type="submit" size="lg" className="w-full" disabled={confirm.isPending}>
            {strings.auth.resetSubmit}
          </Button>
        </form>
      )}
      <Button asChild variant="link" className="w-full">
        <Link to={routes.login}>{strings.auth.back}</Link>
      </Button>
    </AuthCard>
  )
}
