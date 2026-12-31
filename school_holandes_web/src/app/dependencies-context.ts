import { createContext, useContext } from 'react'
import type { Dependencies } from './dependencies'

export const DependenciesContext = createContext<Dependencies | null>(null)

export function useDependencies() {
  const dependencies = useContext(DependenciesContext)
  if (!dependencies) throw new Error('DependenciesContext')
  return dependencies
}
