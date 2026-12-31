import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { FormFields } from '@/components/shared/form/form-fields'
import { useZodForm } from '@/components/shared/form/use-zod-form'
import { SectionCard } from '@/components/shared/section-card'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import { useAction } from '@/hooks/use-action'
import type { School } from '../domain/entities'

const text = strings.settings

const schema = z.object({
  name: validators.required,
  letterhead: validators.required,
  licenseDeadline: validators.required,
  maxSessions: validators.positiveInteger,
})

export function SchoolCard({ school }: { school: School }) {
  const { settings } = useDependencies()
  const form = useZodForm(schema, school)
  const save = useAction(settings.saveSchool)

  return (
    <SectionCard title={text.school}>
      <form className="space-y-4" noValidate onSubmit={form.handleSubmit((values) => save.mutate(values))}>
        <FormFields
          control={form.control}
          fields={[
            { name: 'name', label: text.schoolName },
            { name: 'letterhead', label: text.letterhead, type: 'textarea' },
            { name: 'licenseDeadline', label: text.licenseTime, type: 'time' },
            { name: 'maxSessions', label: text.maxSessions, type: 'number' },
          ]}
        />
        <Button type="submit" disabled={save.isPending}>
          {strings.actions.save}
        </Button>
      </form>
    </SectionCard>
  )
}
