import {type QueryClient} from '@tanstack/react-query'

import {type FeedPage} from '#/state/queries/LegacyPostFeedQuery'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'
import {type Shadow} from './types'

export type {Shadow} from './types'

export interface ProfileShadow {
  followingUri: string | undefined
  muted: boolean | undefined
  mutedOnlyReposts: boolean | undefined
  blockingUri: string | undefined
  verification: app.bsky.actor.defs.VerificationState
  status: app.bsky.actor.defs.StatusView | undefined
  activitySubscription:
    app.bsky.notification.defs.ActivitySubscription | undefined
}

type ShadowUpdateEventPayload = {did: string; shadow: Partial<ProfileShadow>}
export function listenProfileShadowUpdate(
  listener: (payload: ShadowUpdateEventPayload) => void,
): () => void
export function useProfileShadow<T extends bsky.profile.AnyProfileView>(
  profile: T,
): Shadow<T>
export function useMaybeProfileShadow<T extends bsky.profile.AnyProfileView>(
  profile?: T,
): Shadow<T> | undefined
export function useApplyProfileShadow(): <
  T extends bsky.profile.AnyProfileView,
>(
  profile: T,
) => Shadow<T>
export function usePostAuthorShadowFilter(
  data?: Pick<FeedPage, 'slices'>[],
): string[]
export function updateProfileShadow(
  queryClient: QueryClient,
  did: string,
  value: Partial<ProfileShadow>,
): void
export function isProfileShadowApplied<T extends bsky.profile.AnyProfileView>(
  profile: T,
  shadow: Partial<ProfileShadow>,
): boolean
export function mergeShadow<T extends bsky.profile.AnyProfileView>(
  profile: T,
  shadow: Partial<ProfileShadow>,
): Shadow<T>
