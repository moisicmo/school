import { useQuery } from '@tanstack/react-query'
import { useDependencies } from '@/app/dependencies-context'

export function useAcademicYears() {
  const { academicYears } = useDependencies()
  return useQuery({ queryKey: ['academicYears'], queryFn: academicYears.list })
}

export function useCurrentAcademicYear() {
  const { academicYears } = useDependencies()
  return useQuery({ queryKey: ['academicYears', 'current'], queryFn: academicYears.current })
}
