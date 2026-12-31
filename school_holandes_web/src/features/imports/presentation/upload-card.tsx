import { Download, Upload } from 'lucide-react'
import { useState } from 'react'
import { useDependencies } from '@/app/dependencies-context'
import { OptionSelect } from '@/components/shared/option-select'
import { SectionCard } from '@/components/shared/section-card'
import { Button } from '@/components/ui/button'
import { Field, FieldLabel } from '@/components/ui/field'
import { Input } from '@/components/ui/input'
import { strings } from '@/core/constants/strings'
import { saveFile } from '@/core/utils/file'
import { useAction } from '@/hooks/use-action'
import type { ImportType } from '../domain/entities'

const text = strings.imports
const accept = '.xlsx,.xls,.csv'
const options = (Object.keys(text.types) as ImportType[]).map((value) => ({ value, label: text.types[value] }))

export function UploadCard() {
  const { imports } = useDependencies()
  const [type, setType] = useState<ImportType>('ALUMNOS')
  const [file, setFile] = useState<File | null>(null)
  const [inputKey, setInputKey] = useState(0)
  const upload = useAction((selected: File) => imports.upload(type, selected), {
    success: text.accepted,
    onSuccess: () => {
      setFile(null)
      setInputKey((key) => key + 1)
    },
  })
  const template = useAction(async () => saveFile(await imports.template(type), text.templateName(type)), { success: '' })

  return (
    <SectionCard title={text.upload}>
      <div className="grid gap-4 md:grid-cols-2">
        <Field>
          <FieldLabel htmlFor="import-type">{text.type}</FieldLabel>
          <OptionSelect id="import-type" value={type} options={options} onChange={(value) => setType(value as ImportType)} />
        </Field>
        <Field>
          <FieldLabel htmlFor="import-file">{text.file}</FieldLabel>
          <Input key={inputKey} id="import-file" type="file" accept={accept} onChange={(event) => setFile(event.target.files?.[0] ?? null)} />
        </Field>
      </div>
      <div className="flex flex-wrap gap-2">
        <Button disabled={!file || upload.isPending} onClick={() => file && upload.mutate(file)}>
          <Upload />
          {text.send}
        </Button>
        <Button variant="outline" onClick={() => template.mutate()}>
          <Download />
          {text.template}
        </Button>
      </div>
    </SectionCard>
  )
}
