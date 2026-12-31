import { useMutation } from '@tanstack/react-query'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { FormError } from '@/components/shared/form/form-error'
import { FormFields } from '@/components/shared/form/form-fields'
import { useZodForm } from '@/components/shared/form/use-zod-form'
import { SectionCard } from '@/components/shared/section-card'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { Spinner } from '@/components/ui/spinner'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import { ContactEmail } from '@/features/legal/presentation/contact-email'
import { LegalLayout } from '@/features/legal/presentation/legal-layout'

const text = strings.legal.deletion
const schema = z.object({ username: validators.required, password: validators.required, reason: validators.optional })

export function DeleteAccountPage() {
  const { deletion } = useDependencies()
  const form = useZodForm(schema, { username: '', password: '', reason: '' })
  const submit = useMutation({ mutationFn: deletion.submit })

  return (
    <LegalLayout title={text.title} description={text.description}>
      <SectionCard title={text.stepsTitle}>
        <ol className="list-decimal space-y-1 pl-5">
          {text.steps.map((step) => (
            <li key={step}>{step}</li>
          ))}
        </ol>
        <p>
          <strong>{text.deletedTitle}: </strong>
          {text.deleted}
        </p>
        <p>
          <strong>{text.keptTitle}: </strong>
          {text.kept}
        </p>
      </SectionCard>
      <SectionCard title={text.submit}>
        {submit.isSuccess ? (
          <Alert>
            <AlertDescription>{text.sent}</AlertDescription>
          </Alert>
        ) : (
          <form className="space-y-4" noValidate onSubmit={form.handleSubmit((values) => submit.mutate(values))}>
            <FormFields
              control={form.control}
              fields={[
                { name: 'username', label: strings.auth.username, autoComplete: 'username' },
                { name: 'password', label: strings.auth.password, type: 'password', autoComplete: 'current-password' },
                { name: 'reason', label: text.reason, type: 'textarea' },
              ]}
            />
            <FormError error={submit.error} />
            <Button type="submit" variant="destructive" disabled={submit.isPending}>
              {submit.isPending && <Spinner />}
              {text.submit}
            </Button>
          </form>
        )}
        <p className="text-sm text-muted-foreground">
          {text.alternative} <ContactEmail />
        </p>
      </SectionCard>
    </LegalLayout>
  )
}
