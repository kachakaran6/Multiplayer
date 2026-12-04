import { randomInt } from 'crypto';

// Excludes ambiguous characters 0, O, 1, I
export const ROOM_CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

export function generateReadableRoomCode(length = 6): string {
  let out = '';
  for (let i = 0; i < length; i++) {
    out += ROOM_CODE_ALPHABET[randomInt(0, ROOM_CODE_ALPHABET.length)];
  }
  return out;
}

export function normalizeRoomCode(raw: string): string {
  const trimmed = raw.trim();
  const match = trimmed.match(/\/join\/([A-Za-z0-9]{4,12})(?:[/?#]|$)/i);
  const extracted = match ? match[1] : trimmed;
  return extracted.toUpperCase().replace(/[^A-Z0-9]/g, '');
}
