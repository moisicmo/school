import { useQuery } from '@tanstack/react-query'
import { useDependencies } from '@/app/dependencies-context'
import { useCurrentAcademicYear } from '@/features/academic-years/presentation/queries'

export function useLevels() {
  const { courses } = useDependencies()
  const year = useCurrentAcademicYear()
  return useQuery({ queryKey: ['levels', year.data?.id ?? null], queryFn: () => courses.levels(year.data?.id), enabled: !year.isPending })
}

export function useSectionOptions() {
  const { courses } = useDependencies()
  const year = useCurrentAcademicYear()
  const sections = useQuery({ queryKey: ['sections', year.data?.id ?? null], queryFn: () => courses.sections(year.data?.id), enabled: !year.isPending })
  return (sections.data ?? []).map((section) => ({ value: section.id, label: section.fullName }))
}

export function useSectionPicker() {
  const levels = useLevels()
  return (levels.data ?? []).flatMap((level) =>
    level.courses.flatMap((course) => course.sections.map((section) => ({ value: section.id, label: section.fullName, levelId: level.id }))),
  )
}
