import { createHash, createHmac, randomBytes, randomInt, timingSafeEqual } from 'crypto';

export function generateNumericOtp(digits = 6): string {
  const max = 10 ** digits;
  return randomInt(0, max).toString().padStart(digits, '0');
}

export function generateOpaqueToken(byteLength = 32): string {
  return randomBytes(byteLength).toString('base64url');
}

export function hashSecretToken(token: string, secret: string): string {
  return createHmac('sha256', secret).update(token).digest('hex');
}

export function hashOtpCode(code: string, secret: string): string {
  const salt = randomBytes(16).toString('hex');
  const digest = createHmac('sha256', `${secret}:${salt}`).update(code).digest('hex');
  return `${salt}:${digest}`;
}

export function verifyOtpHash(code: string, storedHash: string, secret: string): boolean {
  const parts = storedHash.split(':');
  if (parts.length !== 2) return false;
  const [salt, expectedHex] = parts;
  if (!salt || !expectedHex) return false;

  const actualHex = createHmac('sha256', `${secret}:${salt}`).update(code).digest('hex');
  const expectedBuf = Buffer.from(expectedHex, 'hex');
  const actualBuf = Buffer.from(actualHex, 'hex');
  if (expectedBuf.length !== actualBuf.length) return false;
  return timingSafeEqual(expectedBuf, actualBuf);
}

export function hashRoomCode(code: string, secret: string): string {
  return createHash('sha256').update(`${secret}:${code.toUpperCase()}`).digest('hex');
}
