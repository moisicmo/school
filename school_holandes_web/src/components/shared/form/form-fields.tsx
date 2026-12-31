import { Controller, type Control, type FieldValues, type Path } from 'react-hook-form'
import { OptionSelect, type Option } from '@/components/shared/option-select'
import { Field, FieldDescription, FieldError, FieldGroup, FieldLabel } from '@/components/ui/field'
import { Input } from '@/components/ui/input'
import { Textarea } from '@/components/ui/textarea'

export interface FieldConfig {
  name: string
  label: string
  type?: 'text' | 'email' | 'password' | 'number' | 'date' | 'time' | 'url' | 'file' | 'textarea' | 'select'
  options?: Option[]
  description?: string
  disabled?: boolean
  autoComplete?: string
  accept?: string
}

interface Props<T extends FieldValues> {
  control: Control<T, unknown, any>
  fields: FieldConfig[]
}

export function FormFields<T extends FieldValues>({ control, fields }: Props<T>) {
  return (
    <FieldGroup className="gap-4">
      {fields.map((config) => (
        <Controller
          key={config.name}
          control={control}
          name={config.name as Path<T>}
          render={({ field, fieldState }) => {
            const id = `field-${config.name}`
            const shared = { id, disabled: config.disabled, 'aria-invalid': fieldState.invalid }

            return (
              <Field data-invalid={fieldState.invalid}>
                <FieldLabel htmlFor={id}>{config.label}</FieldLabel>
                {config.type === 'select' ? (
                  <OptionSelect id={id} value={field.value ?? ''} options={config.options ?? []} onChange={field.onChange} invalid={fieldState.invalid} disabled={config.disabled} />
                ) : config.type === 'textarea' ? (
                  <Textarea {...shared} {...field} value={field.value ?? ''} />
                ) : config.type === 'file' ? (
                  <Input {...shared} type="file" accept={config.accept} name={field.name} ref={field.ref} onChange={(event) => field.onChange(event.target.files?.[0])} />
                ) : (
                  <Input {...shared} {...field} value={field.value ?? ''} type={config.type ?? 'text'} autoComplete={config.autoComplete} />
                )}
                {config.description && <FieldDescription>{config.description}</FieldDescription>}
                <FieldError errors={[fieldState.error]} />
              </Field>
            )
          }}
        />
      ))}
    </FieldGroup>
  )
}
