import { useState, type ReactNode } from 'react'
import type { DefaultValues } from 'react-hook-form'
import type { z } from 'zod'
import { FormError } from '@/components/shared/form/form-error'
import { FormFields, type FieldConfig } from '@/components/shared/form/form-fields'
import { useZodForm, type FormSchema } from '@/components/shared/form/use-zod-form'
import { Button } from '@/components/ui/button'
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle, DialogTrigger } from '@/components/ui/dialog'
import { Spinner } from '@/components/ui/spinner'
import { strings } from '@/core/constants/strings'
import { useAction } from '@/hooks/use-action'

interface Props<S extends FormSchema> {
  trigger: ReactNode
  title: string
  description?: string
  schema: S
  defaultValues: DefaultValues<z.input<S>>
  fields: FieldConfig[]
  submitLabel?: string
  successMessage?: string
  onSubmit: (values: z.output<S>) => Promise<unknown>
}

export function FormDialog<S extends FormSchema>({ trigger, title, description, ...content }: Props<S>) {
  const [open, setOpen] = useState(false)

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>{trigger}</DialogTrigger>
      <DialogContent className="max-h-[90svh] overflow-y-auto" aria-describedby={description ? undefined : ''}>
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
          {description && <DialogDescription>{description}</DialogDescription>}
        </DialogHeader>
        <DialogForm {...content} onDone={() => setOpen(false)} />
      </DialogContent>
    </Dialog>
  )
}

type FormProps<S extends FormSchema> = Omit<Props<S>, 'trigger' | 'title' | 'description'> & { onDone: () => void }

function DialogForm<S extends FormSchema>({ schema, defaultValues, fields, submitLabel = strings.actions.save, successMessage, onSubmit, onDone }: FormProps<S>) {
  const form = useZodForm(schema, defaultValues)
  const action = useAction(onSubmit, { success: successMessage, silentError: true, onSuccess: onDone })

  return (
    <form className="space-y-4" noValidate onSubmit={form.handleSubmit((values) => action.mutate(values))}>
      <FormFields control={form.control} fields={fields} />
      <FormError error={action.error} />
      <DialogFooter>
        <Button type="button" variant="outline" onClick={onDone}>
          {strings.actions.cancel}
        </Button>
        <Button type="submit" disabled={action.isPending}>
          {action.isPending && <Spinner />}
          {submitLabel}
        </Button>
      </DialogFooter>
    </form>
  )
}
