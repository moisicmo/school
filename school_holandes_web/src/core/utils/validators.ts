import { z } from 'zod'
import { strings } from '@/core/constants/strings'

export const validators = {
  required: z.string().trim().min(1, strings.errors.required),
  optional: z.string().trim(),
  email: z.string().trim().min(1, strings.errors.required).pipe(z.email(strings.errors.email)),
  optionalEmail: z.union([z.literal(''), z.email(strings.errors.email)]),
  password: z.string().min(8, strings.errors.passwordLength),
  positiveInteger: z.coerce.number(strings.errors.number).int(strings.errors.number).positive(strings.errors.number),
}
