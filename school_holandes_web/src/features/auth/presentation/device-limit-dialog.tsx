import { useState } from 'react'
import { OptionSelect } from '@/components/shared/option-select'
import { Button } from '@/components/ui/button'
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '@/components/ui/dialog'
import { strings } from '@/core/constants/strings'
import { formatDateTime } from '@/core/utils/date'
import type { OpenSession } from '../domain/entities'

interface Props {
  sessions: OpenSession[]
  onSelect: (sessionId: string) => void
  onCancel: () => void
}

export function DeviceLimitDialog({ sessions, onSelect, onCancel }: Props) {
  const [selected, setSelected] = useState('')

  return (
    <Dialog open onOpenChange={(open) => !open && onCancel()}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>{strings.auth.deviceLimitTitle}</DialogTitle>
          <DialogDescription>{strings.auth.deviceLimitDescription}</DialogDescription>
        </DialogHeader>
        <OptionSelect
          value={selected}
          onChange={setSelected}
          label={strings.auth.deviceLimitTitle}
          options={sessions.map((session) => ({ value: session.id, label: `${session.description} · ${strings.auth.lastUse(formatDateTime(session.lastUsedAt))}` }))}
        />
        <DialogFooter>
          <Button variant="outline" onClick={onCancel}>
            {strings.actions.cancel}
          </Button>
          <Button disabled={!selected} onClick={() => onSelect(selected)}>
            {strings.auth.closeAndEnter}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}
