export const MAX_SERVICE_HANDLE_LENGTH: 18
export function makeValidHandle(str: string): string
export function createFullHandle(name: string, domain: string): string
export function isInvalidHandle(handle: string): boolean
export function sanitizeHandle(
  handle: string,
  prefix?: string,
  forceLeftToRight?: boolean,
): string

export interface IsValidHandle {
  handleChars: boolean
  hyphenStartOrEnd: boolean
  frontLengthNotTooShort: boolean
  frontLengthNotTooLong: boolean
  totalLength: boolean
  overall: boolean
}

export function validateServiceHandle(
  str: string,
  userDomain: string,
): IsValidHandle
