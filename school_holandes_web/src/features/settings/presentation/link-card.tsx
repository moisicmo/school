import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { ConfirmButton } from '@/components/shared/confirm-button'
import { FormFields } from '@/components/shared/form/form-fields'
import { useZodForm } from '@/components/shared/form/use-zod-form'
import { SectionCard } from '@/components/shared/section-card'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import { useAction } from '@/hooks/use-action'
import type { ExternalLink } from '../domain/entities'

const text = strings.settings

const schema = z.object({
  url: z.url({ protocol: /^https$/, error: strings.errors.url }),
  text: validators.required,
})

export function LinkCard({ link }: { link: ExternalLink | null }) {
  const { settings } = useDependencies()
  const form = useZodForm(schema, link ?? { url: '', text: '' })
  const save = useAction(settings.saveExternalLink)
  const remove = useAction(settings.removeExternalLink)

  return (
    <SectionCard title={text.link}>
      <form className="space-y-4" noValidate onSubmit={form.handleSubmit((values) => save.mutate(values))}>
        <FormFields
          control={form.control}
          fields={[
            { name: 'url', label: text.linkUrl, type: 'url' },
            { name: 'text', label: text.linkText },
          ]}
        />
        <div className="flex gap-2">
          <Button type="submit" disabled={save.isPending}>
            {strings.actions.save}
          </Button>
          {link && (
            <ConfirmButton variant="outline" size="default" title={text.removeLink} description={text.removeLinkConfirm} onConfirm={() => remove.mutate()}>
              {text.removeLink}
            </ConfirmButton>
          )}
        </div>
      </form>
    </SectionCard>
  )
}
