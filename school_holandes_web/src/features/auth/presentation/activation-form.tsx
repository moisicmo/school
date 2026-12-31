import { useMutation } from '@tanstack/react-query'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { FormError } from '@/components/shared/form/form-error'
import { FormFields } from '@/components/shared/form/form-fields'
import { useZodForm } from '@/components/shared/form/use-zod-form'
import { Button } from '@/components/ui/button'
import { Spinner } from '@/components/ui/spinner'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import type { Profile } from '../domain/entities'
import { AuthCard } from './auth-card'

const text = strings.activation

const schema = z
  .object({ email: validators.email, phone: validators.required, password: validators.password, confirm: validators.required })
  .refine((values) => values.password === values.confirm, { message: strings.errors.passwordMatch, path: ['confirm'] })

export function ActivationForm({ onActivated }: { onActivated: (profile: Profile | null) => void }) {
  const { auth } = useDependencies()
  const form = useZodForm(schema, { email: '', phone: '', password: '', confirm: '' })
  const activation = useMutation({ mutationFn: auth.activate, onSuccess: onActivated })

  return (
    <AuthCard title={text.title} description={text.description}>
      <form className="space-y-4" noValidate onSubmit={form.handleSubmit((values) => activation.mutate(values))}>
        <FormFields
          control={form.control}
          fields={[
            { name: 'email', label: text.email, type: 'email', autoComplete: 'email' },
            { name: 'phone', label: text.phone, autoComplete: 'tel' },
            { name: 'password', label: text.password, type: 'password', autoComplete: 'new-password' },
            { name: 'confirm', label: text.confirm, type: 'password', autoComplete: 'new-password' },
          ]}
        />
        <FormError error={activation.error} />
        <Button type="submit" size="lg" className="w-full" disabled={activation.isPending}>
          {activation.isPending && <Spinner />}
          {text.submit}
        </Button>
      </form>
    </AuthCard>
  )
}
