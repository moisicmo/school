import type { ExternalLink, SchoolInput } from './entities'
import type { SettingsRepository } from './repository'

export function createSettingsUseCases(repository: SettingsRepository) {
  return {
    school: () => repository.school(),
    saveSchool: (input: SchoolInput) => repository.saveSchool(input),
    uploadLogo: (file: File) => repository.uploadLogo(file),
    externalLink: () => repository.externalLink(),
    saveExternalLink: (link: ExternalLink) => repository.saveExternalLink(link),
    removeExternalLink: () => repository.removeExternalLink(),
  }
}

export type SettingsUseCases = ReturnType<typeof createSettingsUseCases>
