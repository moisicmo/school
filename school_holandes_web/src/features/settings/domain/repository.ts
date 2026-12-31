import type { ExternalLink, School, SchoolInput } from './entities'

export interface SettingsRepository {
  school(): Promise<School>
  saveSchool(input: SchoolInput): Promise<void>
  uploadLogo(file: File): Promise<void>
  externalLink(): Promise<ExternalLink | null>
  saveExternalLink(link: ExternalLink): Promise<void>
  removeExternalLink(): Promise<void>
}
