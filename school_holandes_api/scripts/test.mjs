import { execFileSync } from 'node:child_process'
import { existsSync, globSync, rmSync } from 'node:fs'

if (existsSync('.env')) process.loadEnvFile('.env')

const url = process.env.TEST_DATABASE_URL
if (!url || !new URL(url).pathname.endsWith('_test')) {
  console.error('TEST_DATABASE_URL debe apuntar a una base cuyo nombre termine en _test, porque las pruebas la vacían.')
  process.exit(1)
}

const env = { ...process.env, DATABASE_URL: url }
const run = (command, args) => execFileSync(command, args, { stdio: 'inherit', env })

rmSync('dist', { recursive: true, force: true })
run('yarn', ['prisma', 'generate'])
run('yarn', ['prisma', 'migrate', 'deploy'])
run('yarn', ['tsc', '-p', '.'])
run(process.execPath, ['--test', ...globSync('dist/test/*.test.js')])
