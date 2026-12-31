import { randomBytes, scrypt, timingSafeEqual } from 'node:crypto'
import { promisify } from 'node:util'

const derive = promisify(scrypt) as (password: string, salt: Buffer, length: number) => Promise<Buffer>
const keyLength = 64

export const minPasswordLength = 8

export async function hashPassword(password: string) {
  const salt = randomBytes(16)
  const key = await derive(password, salt, keyLength)
  return `${salt.toString('base64')}:${key.toString('base64')}`
}

export async function verifyPassword(password: string, hash: string) {
  const [salt, key] = hash.split(':')
  const expected = Buffer.from(key, 'base64')
  const actual = await derive(password, Buffer.from(salt, 'base64'), keyLength)
  return timingSafeEqual(actual, expected)
}

export const temporaryPassword = () => randomBytes(9).toString('base64url')
