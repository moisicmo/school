import type { ReactNode } from 'react'
import { z } from 'zod'
import { useDependencies } from '@/app/dependencies-context'
import { DataTable } from '@/components/shared/data-table'
import { FormDialog } from '@/components/shared/form/form-dialog'
import type { FieldConfig } from '@/components/shared/form/form-fields'
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from '@/components/ui/dialog'
import { strings } from '@/core/constants/strings'
import { formatDate, today } from '@/core/utils/date'
import { validators } from '@/core/utils/validators'
import type { Option } from '@/components/shared/option-select'
import type { Student } from '../domain/entities'

const text = strings.students

const profileShape = {
  firstNames: validators.required,
  lastNames: validators.required,
  documentId: validators.optional,
  birthDate: validators.optional,
}
const profileSchema = z.object(profileShape)
const newSchema = z.object({ ...profileShape, code: validators.positiveInteger, sectionId: validators.required, startDate: validators.required })
const changeSchema = z.object({ sectionId: validators.required, startDate: validators.required, reason: validators.optional })
const withdrawSchema = z.object({ date: validators.required, reason: validators.required })

const profileFields: FieldConfig[] = [
  { name: 'firstNames', label: text.firstNames },
  { name: 'lastNames', label: text.lastNames },
  { name: 'documentId', label: text.document },
  { name: 'birthDate', label: text.birthDate, type: 'date' },
]

export function NewStudentDialog({ trigger, sections }: { trigger: ReactNode; sections: Option[] }) {
  const { students } = useDependencies()

  return (
    <FormDialog
      trigger={trigger}
      title={text.add}
      schema={newSchema}
      defaultValues={{ code: '', firstNames: '', lastNames: '', documentId: '', birthDate: '', sectionId: '', startDate: today() }}
      fields={[
        { name: 'code', label: text.code, type: 'number' },
        ...profileFields,
        { name: 'sectionId', label: text.section, type: 'select', options: sections },
        { name: 'startDate', label: text.enrollmentDate, type: 'date' },
      ]}
      onSubmit={students.create}
    />
  )
}

export function EditStudentDialog({ trigger, student }: { trigger: ReactNode; student: Student }) {
  const { students } = useDependencies()

  return (
    <FormDialog
      trigger={trigger}
      title={text.editTitle}
      schema={profileSchema}
      defaultValues={{
        firstNames: student.firstNames,
        lastNames: student.lastNames,
        documentId: student.documentId ?? '',
        birthDate: student.birthDate ?? '',
      }}
      fields={profileFields}
      onSubmit={(input) => students.update(student.code, input)}
    />
  )
}

export function ChangeCourseDialog({ trigger, student, sections }: { trigger: ReactNode; student: Student; sections: Option[] }) {
  const { students } = useDependencies()

  return (
    <FormDialog
      trigger={trigger}
      title={`${text.changeCourse} · ${student.firstNames}`}
      description={student.enrollment?.sectionName}
      schema={changeSchema}
      defaultValues={{ sectionId: '', startDate: today(), reason: '' }}
      fields={[
        { name: 'sectionId', label: text.section, type: 'select', options: sections.filter((item) => item.value !== student.enrollment?.sectionId) },
        { name: 'startDate', label: text.from, type: 'date' },
        { name: 'reason', label: text.reason },
      ]}
      onSubmit={(change) => students.changeCourse(student.code, change)}
    />
  )
}

export function WithdrawDialog({ trigger, student }: { trigger: ReactNode; student: Student }) {
  const { students } = useDependencies()

  return (
    <FormDialog
      trigger={trigger}
      title={`${text.withdraw} · ${student.firstNames} ${student.lastNames}`}
      schema={withdrawSchema}
      defaultValues={{ date: today(), reason: '' }}
      fields={[
        { name: 'date', label: text.withdrawDate, type: 'date' },
        { name: 'reason', label: text.reason },
      ]}
      submitLabel={text.withdraw}
      onSubmit={({ date, reason }) => students.withdraw(student.code, date, reason)}
    />
  )
}

export function HistoryDialog({ trigger, student }: { trigger: ReactNode; student: Student }) {
  return (
    <Dialog>
      <DialogTrigger asChild>{trigger}</DialogTrigger>
      <DialogContent className="sm:max-w-2xl" aria-describedby="">
        <DialogHeader>
          <DialogTitle>{text.history}</DialogTitle>
        </DialogHeader>
        <DataTable
          rows={student.history}
          rowKey={(item) => `${item.sectionId}-${item.startDate}`}
          columns={[
            { header: text.section, cell: (item) => item.sectionName },
            { header: text.from, cell: (item) => formatDate(item.startDate) },
            { header: strings.academicYears.end, cell: (item) => (item.endDate ? formatDate(item.endDate) : text.current) },
            { header: text.reason, cell: (item) => item.reason ?? '—' },
          ]}
        />
      </DialogContent>
    </Dialog>
  )
}
