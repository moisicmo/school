import { Role } from '../generated/prisma/enums.js'

export { Role }

export const roles = Object.values(Role)
export const staffRoles = roles.filter((role) => role !== Role.PADRE)
