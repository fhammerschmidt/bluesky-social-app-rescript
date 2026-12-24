import {type QueryClient} from '@tanstack/react-query'

import type * as bsky from '#/types/bsky'

export function unstableProfileViewCacheQueryKey(didOrHandle: string): string[]
export function unstableCacheProfileView(
  queryClient: QueryClient,
  profile: bsky.profile.AnyProfileView,
): void
export function useUnstableProfileViewCache(): {
  getUnstableProfile: (
    didOrHandle: string,
  ) => bsky.profile.AnyProfileView | undefined
}
