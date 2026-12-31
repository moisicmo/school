import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { App } from '@/app/app'
import './index.css'

async function startMockApi() {
  if (import.meta.env.VITE_API_MOCK !== 'true') return
  const { startMockWorker } = await import('@/mocks/browser')
  await startMockWorker()
}

startMockApi().then(() => {
  createRoot(document.getElementById('root')!).render(
    <StrictMode>
      <App />
    </StrictMode>,
  )
})
