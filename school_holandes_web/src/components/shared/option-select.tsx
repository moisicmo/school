import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { strings } from '@/core/constants/strings'

export interface Option {
  value: string
  label: string
}

const emptyValue = '__empty__'

interface Props {
  value: string
  options: Option[]
  onChange: (value: string) => void
  emptyLabel?: string
  placeholder?: string
  id?: string
  label?: string
  invalid?: boolean
  disabled?: boolean
  className?: string
}

export function OptionSelect({ value, options, onChange, emptyLabel, placeholder = strings.common.select, id, label, invalid, disabled, className }: Props) {
  const current = value === '' && emptyLabel ? emptyValue : value

  return (
    <Select value={current} disabled={disabled} onValueChange={(next) => onChange(next === emptyValue ? '' : next)}>
      <SelectTrigger id={id} aria-label={label} aria-invalid={invalid} className={className ?? 'w-full'}>
        <SelectValue placeholder={placeholder} />
      </SelectTrigger>
      <SelectContent>
        {emptyLabel && <SelectItem value={emptyValue}>{emptyLabel}</SelectItem>}
        {options.map((option) => (
          <SelectItem key={option.value} value={option.value}>
            {option.label}
          </SelectItem>
        ))}
      </SelectContent>
    </Select>
  )
}
