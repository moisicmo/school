import { useQuery } from '@tanstack/react-query'
import { useDependencies } from '@/app/dependencies-context'

export const profileKey = ['profile']

export function useProfile() {
  const { auth } = useDependencies()
  return useQuery({ queryKey: profileKey, queryFn: auth.currentStaff, retry: false, staleTime: Infinity })
}
