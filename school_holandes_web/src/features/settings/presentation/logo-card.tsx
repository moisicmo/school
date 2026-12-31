import { useState } from 'react'
import { useDependencies } from '@/app/dependencies-context'
import { SectionCard } from '@/components/shared/section-card'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { strings } from '@/core/constants/strings'
import { useAction } from '@/hooks/use-action'

const text = strings.settings
const accept = 'image/png,image/jpeg,image/svg+xml'

export function LogoCard({ logoUrl }: { logoUrl?: string | null }) {
  const { settings } = useDependencies()
  const [file, setFile] = useState<File | null>(null)
  const upload = useAction(settings.uploadLogo)

  return (
    <SectionCard title={text.logo}>
      {logoUrl && <img src={logoUrl} alt={text.logoAlt} className="h-24 object-contain" />}
      <Input type="file" accept={accept} aria-label={text.logo} onChange={(event) => setFile(event.target.files?.[0] ?? null)} />
      <Button disabled={!file || upload.isPending} onClick={() => file && upload.mutate(file)}>
        {text.uploadLogo}
      </Button>
    </SectionCard>
  )
}
