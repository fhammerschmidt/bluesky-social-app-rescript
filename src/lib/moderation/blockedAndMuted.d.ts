import type * as bsky from '#/types/bsky'
export function isBlockedOrBlocking(
  profile: bsky.profile.AnyProfileView,
): boolean
export function isMuted(
  profile: bsky.profile.AnyProfileView,
):
  | boolean
  | NonNullable<bsky.profile.AnyProfileView['viewer']>['mutedByList']
  | undefined
