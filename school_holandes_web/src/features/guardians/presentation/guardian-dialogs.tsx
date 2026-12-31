import { useState, type ReactNode } from 'react'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { CredentialDialog } from '@/components/shared/credential-dialog'
import { FormDialog } from '@/components/shared/form/form-dialog'
import type { FieldConfig } from '@/components/shared/form/form-fields'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import type { Guardian, InitialCredential, Relationship } from '../domain/entities'

const text = strings.guardians

const relationships: Relationship[] = ['MADRE', 'PADRE', 'TUTOR', 'ABUELO', 'OTRO']

const profileShape = {
  firstNames: validators.required,
  lastNames: validators.required,
  email: validators.optionalEmail,
  phone: validators.required,
}
const childShape = { studentCode: validators.positiveInteger, relationship: z.enum(relationships, strings.errors.required) }
const profileSchema = z.object(profileShape)
const newSchema = z.object({ documentId: validators.required, ...profileShape, ...childShape })
const linkSchema = z.object(childShape)

const profileFields: FieldConfig[] = [
  { name: 'firstNames', label: text.firstNames },
  { name: 'lastNames', label: text.lastNames },
  { name: 'email', label: text.email, type: 'email' },
  { name: 'phone', label: text.phone },
]

const childFields: FieldConfig[] = [
  { name: 'studentCode', label: text.student, type: 'number' },
  { name: 'relationship', label: text.relationship, type: 'select', options: relationships.map((value) => ({ value, label: text.relationships[value] })) },
]

export function NewGuardianDialog({ trigger }: { trigger: ReactNode }) {
  const { guardians } = useDependencies()
  const [credential, setCredential] = useState<InitialCredential | null>(null)

  return (
    <>
      <FormDialog
        trigger={trigger}
        title={text.add}
        schema={newSchema}
        defaultValues={{ documentId: '', firstNames: '', lastNames: '', email: '', phone: '', studentCode: '', relationship: 'MADRE' }}
        fields={[{ name: 'documentId', label: text.document }, ...profileFields, ...childFields]}
        onSubmit={async (input) => setCredential(await guardians.create(input))}
      />
      <CredentialDialog credential={credential} onClose={() => setCredential(null)} />
    </>
  )
}

export function EditGuardianDialog({ trigger, guardian }: { trigger: ReactNode; guardian: Guardian }) {
  const { guardians } = useDependencies()

  return (
    <FormDialog
      trigger={trigger}
      title={text.editTitle}
      schema={profileSchema}
      defaultValues={{ firstNames: guardian.firstNames, lastNames: guardian.lastNames, email: guardian.email ?? '', phone: guardian.phone }}
      fields={profileFields}
      onSubmit={(input) => guardians.update(guardian.id, input)}
    />
  )
}

export function LinkChildDialog({ trigger, guardian }: { trigger: ReactNode; guardian: Guardian }) {
  const { guardians } = useDependencies()

  return (
    <FormDialog
      trigger={trigger}
      title={`${text.link} · ${guardian.firstNames}`}
      schema={linkSchema}
      defaultValues={{ studentCode: '', relationship: 'MADRE' }}
      fields={childFields}
      onSubmit={({ studentCode, relationship }) => guardians.link(guardian.id, studentCode, relationship)}
    />
  )
}
