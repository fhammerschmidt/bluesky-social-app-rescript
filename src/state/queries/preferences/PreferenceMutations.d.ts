import {type BskyFeedViewPreference} from '@bsky/sdk'
import {type LabelPreference} from '@bsky/sdk/moderation'
import {type UseMutationResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import {type ThreadViewPreferences} from './types'

type SavedFeed = app.bsky.actor.defs.SavedFeed
type MutedWord = app.bsky.actor.defs.MutedWord
type LabelInput = {
  label: string
  visibility: LabelPreference
  labelerDid?: string
}
type RequiredLabelInput = {
  label: string
  visibility: LabelPreference
  labelerDid: string | undefined
}
type Mutation<T, E = Error> = UseMutationResult<void, E, T>
export function useClearPreferencesMutation(): Mutation<void>
export function usePreferencesSetContentLabelMutation(): Mutation<
  RequiredLabelInput,
  unknown
>
export function useSetContentLabelMutation(): Mutation<LabelInput>
export function usePreferencesSetAdultContentMutation(): Mutation<
  {enabled: boolean},
  unknown
>
export function useSetFeedViewPreferencesMutation(): Mutation<
  Partial<BskyFeedViewPreference>,
  unknown
>
export function useSetThreadViewPreferencesMutation(options: {
  onSuccess?: (data: void, variables: Partial<ThreadViewPreferences>) => void
  onError?: (error: unknown) => void
}): Mutation<Partial<ThreadViewPreferences>, unknown>
export function useOverwriteSavedFeedsMutation(): Mutation<SavedFeed[], unknown>
export function useAddSavedFeedsMutation(): Mutation<
  Pick<SavedFeed, 'type' | 'value' | 'pinned'>[],
  unknown
>
export function useRemoveFeedMutation(): Mutation<
  Pick<SavedFeed, 'id'>,
  unknown
>
export function useReplaceForYouWithDiscoverFeedMutation(): Mutation<{
  forYouFeedConfig: SavedFeed | undefined
  discoverFeedConfig: SavedFeed | undefined
}>
export function useUpdateSavedFeedsMutation(): Mutation<SavedFeed[], unknown>
export function useUpsertMutedWordsMutation(): Mutation<MutedWord[]>
export function useUpdateMutedWordMutation(): Mutation<MutedWord>
export function useRemoveMutedWordMutation(): Mutation<MutedWord>
export function useRemoveMutedWordsMutation(): Mutation<MutedWord[]>
export function useQueueNudgesMutation(): Mutation<string | string[]>
export function useDismissNudgesMutation(): Mutation<string | string[]>
export function useSetActiveProgressGuideMutation(): Mutation<
  app.bsky.actor.defs.BskyAppProgressGuide | undefined
>
export function useSetIsBetaUserMutation(): Mutation<boolean>
export function useSetHidePostViewCountsMutation(): Mutation<boolean>
export function useSetVerificationPrefsMutation(): Mutation<
  app.bsky.actor.defs.VerificationPrefs,
  unknown
>
