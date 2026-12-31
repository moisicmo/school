import { DataTable } from '@/components/shared/data-table'
import { StatusBadge, type Tone } from '@/components/shared/status-badge'
import { strings } from '@/core/constants/strings'
import { formatDate, formatDateTime } from '@/core/utils/date'
import type { Incident, IncidentState, IncidentType } from '../domain/entities'

const text = strings.kardex

const typeTones: Record<IncidentType, Tone> = {
  FALTA: 'danger',
  ATRASO: 'warning',
  LICENCIA: 'info',
  FALTANTE_DIA: 'danger',
  TAREA_NO_HECHA: 'warning',
  LLAMADA_ATENCION: 'danger',
  FELICITACION: 'success',
  PRESENTE: 'success',
}

const stateTones: Record<IncidentState, Tone> = { VIGENTE: 'neutral', CORREGIDA: 'info', ANULADA: 'neutral' }

export function IncidentTable({ incidents }: { incidents: Incident[] }) {
  return (
    <DataTable
      rows={incidents}
      rowKey={(item) => `${item.date}-${item.time}-${item.originalType}-${item.subject}`}
      columns={[
        {
          header: text.date,
          cell: (item) => (
            <>
              <p>{formatDate(item.date)}</p>
              <p className="text-xs text-muted-foreground">{item.time}</p>
            </>
          ),
        },
        { header: text.type, cell: (item) => <StatusBadge tone={typeTones[item.currentType]}>{text.types[item.currentType]}</StatusBadge> },
        {
          header: text.subject,
          cell: (item) => (
            <>
              <p>{item.subject ?? '—'}</p>
              <p className="max-w-64 text-xs whitespace-normal text-muted-foreground">{item.description}</p>
            </>
          ),
        },
        { header: text.author, cell: (item) => item.author },
        {
          header: strings.common.status,
          cell: (item) => (
            <div className="max-w-72 space-y-1 whitespace-normal">
              <StatusBadge tone={stateTones[item.state]}>{text.states[item.state]}</StatusBadge>
              {item.changes.map((change) => (
                <p key={change.date} className="text-xs text-muted-foreground">
                  {`${text.original(text.types[item.originalType])} ${change.reason} · ${change.author}, ${formatDateTime(change.date)}`}
                </p>
              ))}
            </div>
          ),
        },
      ]}
    />
  )
}
