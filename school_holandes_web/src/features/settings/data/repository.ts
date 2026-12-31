import { endpoints } from '@/core/constants/api'
import type { HttpClient } from '@/core/network/http-client'
import type { ExternalLink } from '../domain/entities'
import type { SettingsRepository } from '../domain/repository'

interface SchoolDto {
  nombre: string
  membrete: string
  horaLimiteLicencia: string
  maxSesionesPorUsuario: number
  logo?: { url: string } | null
}

export function createSettingsRepository(http: HttpClient): SettingsRepository {
  return {
    async school() {
      const dto = await http.get<SchoolDto>(endpoints.school)
      return {
        name: dto.nombre,
        letterhead: dto.membrete,
        licenseDeadline: dto.horaLimiteLicencia,
        maxSessions: dto.maxSesionesPorUsuario,
        logoUrl: dto.logo?.url,
      }
    },
    saveSchool: (input) =>
      http.put(endpoints.school, {
        nombre: input.name,
        membrete: input.letterhead,
        horaLimiteLicencia: input.licenseDeadline,
        maxSesionesPorUsuario: input.maxSessions,
      }),
    async uploadLogo(file) {
      const form = new FormData()
      form.set('archivo', file)
      await http.put(endpoints.schoolLogo, form)
    },
    async externalLink() {
      const dto = await http.get<{ url: string; texto: string } | undefined>(endpoints.externalLink)
      return dto ? { url: dto.url, text: dto.texto } : null
    },
    saveExternalLink: (link: ExternalLink) => http.put(endpoints.externalLink, { url: link.url, texto: link.text }),
    removeExternalLink: () => http.delete(endpoints.externalLink),
  }
}
