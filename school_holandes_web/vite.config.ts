import tailwindcss from '@tailwindcss/vite'
import react from '@vitejs/plugin-react'
import { rm } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'
import { defineConfig, loadEnv, type Plugin } from 'vite'

function removeMockWorker(isMocked: boolean): Plugin {
  return {
    name: 'remove-mock-worker',
    apply: 'build',
    async closeBundle() {
      if (!isMocked) await rm(fileURLToPath(new URL('./dist/mockServiceWorker.js', import.meta.url)), { force: true })
    },
  }
}

export default defineConfig(({ mode }) => ({
  server: mode === 'real' ? { proxy: { '/api/v1': 'http://127.0.0.1:3000' } } : {},
  plugins: [react(), tailwindcss(), removeMockWorker(loadEnv(mode, process.cwd()).VITE_API_MOCK === 'true')],
  resolve: {
    alias: { '@': fileURLToPath(new URL('./src', import.meta.url)) },
  },
}))
