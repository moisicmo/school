import { z } from 'zod'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'

const fields = { newPassword: validators.password, repeatPassword: validators.required }

const matches = (values: { newPassword: string; repeatPassword: string }) => values.newPassword === values.repeatPassword

const mismatch = { message: strings.errors.passwordMatch, path: ['repeatPassword'] }

export const resetSchema = z.object(fields).refine(matches, mismatch)

export const changeSchema = z.object({ currentPassword: validators.required, ...fields }).refine(matches, mismatch)

export const newPasswordFields = [
  { name: 'newPassword', label: strings.auth.newPassword, type: 'password' as const, autoComplete: 'new-password' },
  { name: 'repeatPassword', label: strings.auth.repeatPassword, type: 'password' as const, autoComplete: 'new-password' },
]
