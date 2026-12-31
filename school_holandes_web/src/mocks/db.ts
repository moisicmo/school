import { storageKeys } from '@/core/constants/storage-keys'
import { createSeed, type Database } from './seed'

let database: Database | null = null

const storage = () => (typeof localStorage === 'undefined' ? null : localStorage)

export function db(): Database {
  if (database) return database
  const stored = storage()?.getItem(storageKeys.mockDatabase)
  database = stored ? (JSON.parse(stored) as Database) : createSeed()
  return database
}

export function persist() {
  storage()?.setItem(storageKeys.mockDatabase, JSON.stringify(database))
}

export function resetDatabase() {
  database = createSeed()
  persist()
}
