export interface School {
  name: string
  letterhead: string
  licenseDeadline: string
  maxSessions: number
  logoUrl?: string | null
}

export type SchoolInput = Omit<School, 'logoUrl'>

export interface ExternalLink {
  url: string
  text: string
}
