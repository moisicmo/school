import { useQuery } from '@tanstack/react-query'
import { useDependencies } from '@/app/dependencies-context'

export function useKardexSections() {
  const { courses } = useDependencies()
  return useQuery({ queryKey: ['sections', 'all'], queryFn: () => courses.sections() })
}

export function useKardexPeriods() {
  const { academicYears } = useDependencies()
  const yearId = useKardexSections().data?.[0]?.academicYearId
  const year = useQuery({ queryKey: ['academicYear', yearId], queryFn: () => academicYears.get(yearId!), enabled: !!yearId })
  return year.data?.periods ?? []
}
