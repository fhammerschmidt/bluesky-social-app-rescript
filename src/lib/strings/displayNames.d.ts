// Temporary TypeScript boundary until the remaining callers move to ReScript.
import {type ModerationUI} from '@bsky/sdk/moderation'

export function sanitizeDisplayName(
  str: string,
  moderation?: ModerationUI,
): string
export function combinedDisplayName({
  handle,
  displayName,
}: {
  handle?: string
  displayName?: string
}): string
