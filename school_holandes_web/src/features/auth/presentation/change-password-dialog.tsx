import type { ReactNode } from 'react'
import { useDependencies } from '@/app/dependencies-context'
import { FormDialog } from '@/components/shared/form/form-dialog'
import { strings } from '@/core/constants/strings'
import { changeSchema, newPasswordFields } from './password-schema'

export function ChangePasswordDialog({ trigger }: { trigger: ReactNode }) {
  const { auth } = useDependencies()

  return (
    <FormDialog
      trigger={trigger}
      title={strings.nav.changePassword}
      schema={changeSchema}
      defaultValues={{ currentPassword: '', newPassword: '', repeatPassword: '' }}
      fields={[{ name: 'currentPassword', label: strings.auth.currentPassword, type: 'password', autoComplete: 'current-password' }, ...newPasswordFields]}
      successMessage={strings.auth.passwordChanged}
      onSubmit={({ currentPassword, newPassword }) => auth.changePassword(currentPassword, newPassword)}
    />
  )
}
