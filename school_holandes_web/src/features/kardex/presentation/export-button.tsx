import { useQuery } from '@tanstack/react-query'
import { Download, FileText } from 'lucide-react'
import { useState } from 'react'
import { useDependencies } from '@/app/dependencies-context'
import { Button } from '@/components/ui/button'
import { Spinner } from '@/components/ui/spinner'
import { strings } from '@/core/constants/strings'
import { useAction } from '@/hooks/use-action'
import type { KardexFilters } from '../domain/entities'

const text = strings.kardex
const pollingInterval = 1000

export function ExportButton({ code, filters }: { code: number; filters: KardexFilters }) {
  const { kardex } = useDependencies()
  const [exportId, setExportId] = useState<string | null>(null)
  const request = useAction(() => kardex.requestExport(code, filters), { success: '', onSuccess: (job) => setExportId(job.id) })
  const status = useQuery({
    queryKey: ['kardexExport', exportId],
    queryFn: () => kardex.exportStatus(exportId!),
    enabled: !!exportId,
    refetchInterval: (query) => (query.state.data?.state === 'EN_PROCESO' ? pollingInterval : false),
  })
  const job = exportId ? status.data : undefined
  const isWorking = request.isPending || (!!exportId && (!job || job.state === 'EN_PROCESO'))

  if (job?.state === 'LISTA' && job.downloadUrl) {
    return (
      <Button asChild>
        <a href={job.downloadUrl} download={`kardex-${code}.pdf`} rel="noopener noreferrer">
          <Download />
          {text.download}
        </a>
      </Button>
    )
  }

  return (
    <div className="flex items-center gap-2">
      {job && (job.state === 'FALLIDA' || job.state === 'VENCIDA') && <p className="text-sm text-destructive">{text.exportStates[job.state]}</p>}
      <Button disabled={isWorking} onClick={() => request.mutate()}>
        {isWorking ? <Spinner /> : <FileText />}
        {isWorking ? text.generating : text.export}
      </Button>
    </div>
  )
}
