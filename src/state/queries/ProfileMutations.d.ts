import {type AtUriString} from '@atproto/syntax'

import {type Shadow} from '#/state/cache/types'
import {type Metrics} from '#/analytics/metrics'
import type * as bsky from '#/types/bsky'

type Toggle<T> = readonly [() => Promise<T>, () => Promise<T>]
export function useProfileFollowMutationQueue(
  profile: Shadow<bsky.profile.AnyProfileView>,
  logContext: Metrics['profile:follow']['logContext'],
  position?: number,
  contextProfileDid?: string,
): Toggle<AtUriString | undefined>
export function useProfileMuteMutationQueue(
  profile: Shadow<bsky.profile.AnyProfileView>,
): Toggle<boolean | undefined>
export function useProfileMuteRepostsMutationQueue(
  profile: Shadow<bsky.profile.AnyProfileView>,
): Toggle<boolean>
export function useProfileBlockMutationQueue(
  profile: Shadow<bsky.profile.AnyProfileView>,
): Toggle<AtUriString | undefined>
