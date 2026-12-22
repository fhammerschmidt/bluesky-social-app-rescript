// Temporary TypeScript boundary until the remaining callers move to ReScript.
import type * as tldts from 'tldts'

export function isEmailMaybeInvalid(
  email: string,
  dynamicTldts: typeof tldts,
): boolean
