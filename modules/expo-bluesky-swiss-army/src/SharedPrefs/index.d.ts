export function setValue(
  key: string,
  value: string | number | boolean | null | undefined,
): void
export function removeValue(key: string): void
export function getString(key: string): string | null
export function getNumber(key: string): number | null
export function getBool(key: string): boolean | null
export function addToSet(key: string, value: string): void
export function removeFromSet(key: string, value: string): void
export function setContains(key: string, value: string): boolean
