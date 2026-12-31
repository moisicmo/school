import { useMutation, useQueryClient } from '@tanstack/react-query'
import { toast } from 'sonner'
import { strings } from '@/core/constants/strings'

interface Options<Result> {
  success?: string
  silentError?: boolean
  onSuccess?: (result: Result) => void
}

export function useAction<Input = void, Result = void>(
  action: (input: Input) => Promise<Result>,
  { success = strings.common.saved, silentError = false, onSuccess }: Options<Result> = {},
) {
  const queryClient = useQueryClient()

  return useMutation({
    mutationFn: action,
    onSuccess: async (result) => {
      await queryClient.invalidateQueries()
      if (success) toast.success(success)
      onSuccess?.(result)
    },
    onError: (error) => {
      if (!silentError) toast.error(error.message)
    },
  })
}
