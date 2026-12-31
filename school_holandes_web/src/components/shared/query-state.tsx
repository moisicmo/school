import type { ReactNode } from 'react'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { Skeleton } from '@/components/ui/skeleton'
import { strings } from '@/core/constants/strings'

interface Props<T> {
  query: { data: T | undefined; error: Error | null; refetch: () => unknown }
  children: (data: T) => ReactNode
}

export function QueryState<T>({ query, children }: Props<T>) {
  if (query.data !== undefined) return <>{children(query.data)}</>

  if (query.error) {
    return (
      <Alert variant="destructive">
        <AlertDescription className="flex items-center justify-between gap-4">
          {query.error.message}
          <Button variant="outline" size="sm" onClick={() => query.refetch()}>
            {strings.actions.retry}
          </Button>
        </AlertDescription>
      </Alert>
    )
  }

  return (
    <div className="space-y-2" aria-label={strings.common.loading}>
      <Skeleton className="h-10 w-full" />
      <Skeleton className="h-10 w-full" />
      <Skeleton className="h-10 w-full" />
    </div>
  )
}
