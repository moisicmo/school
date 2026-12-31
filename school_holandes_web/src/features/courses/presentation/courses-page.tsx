import { Pencil, Plus, X } from 'lucide-react'
import type { ReactNode } from 'react'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { ConfirmButton } from '@/components/shared/confirm-button'
import { FormDialog } from '@/components/shared/form/form-dialog'
import { PageHeader } from '@/components/shared/page-header'
import { QueryState } from '@/components/shared/query-state'
import { SectionCard } from '@/components/shared/section-card'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { strings } from '@/core/constants/strings'
import { validators } from '@/core/utils/validators'
import { useCurrentAcademicYear } from '@/features/academic-years/presentation/queries'
import { useAction } from '@/hooks/use-action'
import type { NamedInput } from '../domain/entities'
import { useLevels } from './queries'

const text = strings.courses
const namedSchema = z.object({ name: validators.required, order: validators.positiveInteger })
const sectionSchema = z.object({ name: validators.required })

interface NamedDialogProps {
  trigger: ReactNode
  title: string
  label: string
  initial: NamedInput
  onSubmit: (input: NamedInput) => Promise<unknown>
}

function NamedDialog({ label, initial, ...props }: NamedDialogProps) {
  return (
    <FormDialog
      {...props}
      schema={namedSchema}
      defaultValues={initial}
      fields={[
        { name: 'name', label },
        { name: 'order', label: text.order, type: 'number' },
      ]}
    />
  )
}

export function CoursesPage() {
  const { courses } = useDependencies()
  const year = useCurrentAcademicYear()
  const levels = useLevels()
  const deleteSection = useAction(courses.deleteSection)
  const yearId = year.data?.id

  return (
    <>
      <PageHeader
        title={text.title}
        description={text.description}
        actions={
          <NamedDialog
            trigger={
              <Button>
                <Plus />
                {text.addLevel}
              </Button>
            }
            title={text.addLevel}
            label={text.levelName}
            initial={{ name: '', order: (levels.data?.length ?? 0) + 1 }}
            onSubmit={(input) => courses.saveLevel(input)}
          />
        }
      />
      {year.data === null && (
        <Alert>
          <AlertDescription>{strings.academicYears.noCurrent}</AlertDescription>
        </Alert>
      )}
      <QueryState query={levels}>
        {(items) =>
          items.map((level) => (
            <SectionCard
              key={level.id}
              title={level.name}
              actions={
                <>
                  <NamedDialog
                    trigger={
                      <Button variant="ghost" size="icon-sm" aria-label={`${strings.actions.edit} ${level.name}`}>
                        <Pencil />
                      </Button>
                    }
                    title={strings.actions.edit}
                    label={text.levelName}
                    initial={level}
                    onSubmit={(input) => courses.saveLevel(input, level.id)}
                  />
                  <NamedDialog
                    trigger={
                      <Button variant="outline" size="sm">
                        <Plus />
                        {text.addCourse}
                      </Button>
                    }
                    title={text.addCourse}
                    label={text.courseName}
                    initial={{ name: '', order: level.courses.length + 1 }}
                    onSubmit={(input) => courses.createCourse(level.id, input)}
                  />
                </>
              }
            >
              {level.courses.length === 0 && <p className="text-sm text-muted-foreground">{text.noCourses}</p>}
              {level.courses.map((course) => (
                <div key={course.id} className="flex flex-wrap items-center gap-2 border-b pb-3 last:border-0 last:pb-0">
                  <div className="flex w-56 items-center gap-1 font-medium">
                    {course.name}
                    <NamedDialog
                      trigger={
                        <Button variant="ghost" size="icon-sm" aria-label={`${strings.actions.edit} ${course.name}`}>
                          <Pencil />
                        </Button>
                      }
                      title={strings.actions.edit}
                      label={text.courseName}
                      initial={course}
                      onSubmit={(input) => courses.updateCourse(course.id, input)}
                    />
                  </div>
                  {course.sections.map((section) => (
                    <div key={section.id} className="flex items-center gap-2 rounded-md border bg-muted py-1 pr-1 pl-3 text-sm">
                      <span className="font-medium">{section.name}</span>
                      <span className="text-muted-foreground">{text.students(section.students)}</span>
                      <ConfirmButton
                        size="icon-sm"
                        aria-label={`${strings.actions.delete} ${section.fullName}`}
                        title={strings.actions.delete}
                        description={text.deleteSection(section.fullName)}
                        onConfirm={() => deleteSection.mutate(section.id)}
                      >
                        <X />
                      </ConfirmButton>
                    </div>
                  ))}
                  {yearId && (
                    <FormDialog
                      trigger={
                        <Button variant="ghost" size="sm">
                          <Plus />
                          {text.addSection}
                        </Button>
                      }
                      title={`${text.addSection} · ${course.name}`}
                      schema={sectionSchema}
                      defaultValues={{ name: '' }}
                      fields={[{ name: 'name', label: text.sectionName }]}
                      onSubmit={({ name }) => courses.createSection(course.id, yearId, name)}
                    />
                  )}
                </div>
              ))}
            </SectionCard>
          ))
        }
      </QueryState>
    </>
  )
}
