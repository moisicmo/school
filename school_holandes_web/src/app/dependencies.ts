import { createHttpClient } from '@/core/network/http-client'
import type { TokenStorage } from '@/core/storage/token-storage'
import { createDeletionRepository } from '@/features/account-deletion/data/repository'
import { createDeletionUseCases } from '@/features/account-deletion/domain/use-cases'
import { createAcademicYearRepository } from '@/features/academic-years/data/repository'
import { createAcademicYearUseCases } from '@/features/academic-years/domain/use-cases'
import { createAssignmentRepository } from '@/features/assignments/data/repository'
import { createAssignmentUseCases } from '@/features/assignments/domain/use-cases'
import { createAuthRepository } from '@/features/auth/data/repository'
import { createAuthUseCases } from '@/features/auth/domain/use-cases'
import { createCourseRepository } from '@/features/courses/data/repository'
import { createCourseUseCases } from '@/features/courses/domain/use-cases'
import { createGuardianRepository } from '@/features/guardians/data/repository'
import { createGuardianUseCases } from '@/features/guardians/domain/use-cases'
import { createImportRepository } from '@/features/imports/data/repository'
import { createImportUseCases } from '@/features/imports/domain/use-cases'
import { createPushRepository } from '@/features/push/data/repository'
import { createPushUseCases } from '@/features/push/domain/use-cases'
import { createScheduleRepository } from '@/features/schedule/data/repository'
import { createScheduleUseCases } from '@/features/schedule/domain/use-cases'
import { createSettingsRepository } from '@/features/settings/data/repository'
import { createSettingsUseCases } from '@/features/settings/domain/use-cases'
import { createKardexRepository } from '@/features/kardex/data/repository'
import { createKardexUseCases } from '@/features/kardex/domain/use-cases'
import { createStudentRepository } from '@/features/students/data/repository'
import { createStudentUseCases } from '@/features/students/domain/use-cases'
import { createSubjectRepository } from '@/features/subjects/data/repository'
import { createSubjectUseCases } from '@/features/subjects/domain/use-cases'
import { createUserRepository } from '@/features/users/data/repository'
import { createUserUseCases } from '@/features/users/domain/use-cases'

interface Config {
  baseUrl: string
  tokens: TokenStorage
  onSessionExpired: () => void
}

export function createDependencies(config: Config) {
  const http = createHttpClient(config)

  return {
    auth: createAuthUseCases(createAuthRepository(http, config.tokens)),
    users: createUserUseCases(createUserRepository(http)),
    academicYears: createAcademicYearUseCases(createAcademicYearRepository(http)),
    courses: createCourseUseCases(createCourseRepository(http)),
    subjects: createSubjectUseCases(createSubjectRepository(http)),
    assignments: createAssignmentUseCases(createAssignmentRepository(http)),
    schedule: createScheduleUseCases(createScheduleRepository(http)),
    students: createStudentUseCases(createStudentRepository(http)),
    guardians: createGuardianUseCases(createGuardianRepository(http)),
    imports: createImportUseCases(createImportRepository(http)),
    deletion: createDeletionUseCases(createDeletionRepository(http, config.tokens)),
    kardex: createKardexUseCases(createKardexRepository(http)),
    push: createPushUseCases(createPushRepository(http)),
    settings: createSettingsUseCases(createSettingsRepository(http)),
  }
}

export type Dependencies = ReturnType<typeof createDependencies>
