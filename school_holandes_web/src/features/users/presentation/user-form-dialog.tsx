import type { ReactNode } from 'react'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { FormDialog } from '@/components/shared/form/form-dialog'
import { strings } from '@/core/constants/strings'
import type { InitialCredential } from '@/core/domain/credential'
import { validators } from '@/core/utils/validators'
import type { StaffRole, User } from '../domain/entities'

const text = strings.users

export const staffRoles: StaffRole[] = ['PROFESOR', 'REGENTE', 'ADMINISTRATIVO', 'DIRECCION']

export const roleOptions = staffRoles.map((value) => ({ value, label: strings.roles[value] }))

const schema = z.object({
  fullName: validators.required,
  username: validators.required,
  email: validators.email,
  role: z.enum(staffRoles, strings.errors.required),
})

interface Props {
  trigger: ReactNode
  user?: User
  onCreated?: (credential: InitialCredential) => void
}

export function UserFormDialog({ trigger, user, onCreated }: Props) {
  const { users } = useDependencies()

  return (
    <FormDialog
      trigger={trigger}
      title={user ? text.editTitle : text.add}
      schema={schema}
      defaultValues={{
        fullName: user?.fullName ?? '',
        username: user?.username ?? '',
        email: user?.email ?? '',
        role: (user?.roles[0] as StaffRole | undefined) ?? 'PROFESOR',
      }}
      fields={[
        { name: 'fullName', label: text.fullName },
        { name: 'username', label: text.username },
        { name: 'email', label: text.email, type: 'email' },
        { name: 'role', label: text.role, type: 'select', options: roleOptions },
      ]}
      onSubmit={async (input) => {
        const credential = await users.save(input, user?.id)
        if (credential) onCreated?.(credential)
      }}
    />
  )
}
