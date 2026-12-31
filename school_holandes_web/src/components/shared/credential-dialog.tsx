import { Button } from '@/components/ui/button'
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '@/components/ui/dialog'
import { strings } from '@/core/constants/strings'
import type { InitialCredential } from '@/core/domain/credential'

const text = strings.credential

export function CredentialDialog({ credential, onClose }: { credential: InitialCredential | null; onClose: () => void }) {
  return (
    <Dialog open={credential !== null} onOpenChange={(open) => !open && onClose()}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>{text.title}</DialogTitle>
          <DialogDescription>{text.description}</DialogDescription>
        </DialogHeader>
        <dl className="grid grid-cols-2 gap-2 rounded-lg bg-muted p-4 text-sm">
          <dt>{text.username}</dt>
          <dd className="font-semibold select-all">{credential?.username}</dd>
          <dt>{text.password}</dt>
          <dd className="font-semibold select-all">{credential?.password}</dd>
        </dl>
        <DialogFooter>
          <Button onClick={onClose}>{strings.actions.close}</Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}
