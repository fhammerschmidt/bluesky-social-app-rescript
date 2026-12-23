import {type ModerationUI} from '@bsky/sdk/moderation'

import type * as bsky from '#/types/bsky'
export function createSanitizedDisplayName(
  profile: bsky.profile.AnyProfileView,
  noAt?: boolean,
  moderation?: ModerationUI,
): string
