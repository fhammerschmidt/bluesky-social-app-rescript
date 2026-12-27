type labelInput = {
  label: string,
  visibility: SdkModerationTypes.labelPreference,
  labelerDid?: string,
}

type adultInput = {enabled: bool}

type threadCallbacks = {
  onSuccess?: (unit, BskyPreferences.threadViewPatch) => unit,
  onError?: JsPromise.reason => unit,
}

type removeFeed = {id: string}

type replaceFeeds = {
  forYouFeedConfig: option<RescriptAtproto.SavedFeed.t>,
  discoverFeedConfig: option<RescriptAtproto.SavedFeed.t>,
}

@unboxed type nudges = Single(string) | Many(array<string>)
let useClearPreferencesMutation: unit => ReactQuery.variableMutationResult<unit, unit>

let usePreferencesSetContentLabelMutation: unit => ReactQuery.variableMutationResult<
  labelInput,
  unit,
>

let useSetContentLabelMutation: unit => ReactQuery.variableMutationResult<labelInput, unit>

let usePreferencesSetAdultContentMutation: unit => ReactQuery.variableMutationResult<
  adultInput,
  unit,
>

let useSetFeedViewPreferencesMutation: unit => ReactQuery.variableMutationResult<
  BskyPreferences.feedViewPatch,
  unit,
>

let useSetThreadViewPreferencesMutation: threadCallbacks => ReactQuery.variableMutationResult<
  BskyPreferences.threadViewPatch,
  unit,
>

let useOverwriteSavedFeedsMutation: unit => ReactQuery.variableMutationResult<
  array<RescriptAtproto.SavedFeed.t>,
  unit,
>

let useAddSavedFeedsMutation: unit => ReactQuery.variableMutationResult<
  array<BskyPreferences.addFeed>,
  unit,
>

let useRemoveFeedMutation: unit => ReactQuery.variableMutationResult<removeFeed, unit>

let useReplaceForYouWithDiscoverFeedMutation: unit => ReactQuery.variableMutationResult<
  replaceFeeds,
  unit,
>

let useUpdateSavedFeedsMutation: unit => ReactQuery.variableMutationResult<
  array<RescriptAtproto.SavedFeed.t>,
  unit,
>

let useUpsertMutedWordsMutation: unit => ReactQuery.variableMutationResult<
  array<SdkModerationTypes.mutedWord>,
  unit,
>

let useUpdateMutedWordMutation: unit => ReactQuery.variableMutationResult<
  SdkModerationTypes.mutedWord,
  unit,
>

let useRemoveMutedWordMutation: unit => ReactQuery.variableMutationResult<
  SdkModerationTypes.mutedWord,
  unit,
>

let useRemoveMutedWordsMutation: unit => ReactQuery.variableMutationResult<
  array<SdkModerationTypes.mutedWord>,
  unit,
>

let useQueueNudgesMutation: unit => ReactQuery.variableMutationResult<nudges, unit>
let useDismissNudgesMutation: unit => ReactQuery.variableMutationResult<nudges, unit>

let useSetActiveProgressGuideMutation: unit => ReactQuery.variableMutationResult<
  option<BskyPreferences.progressGuide>,
  unit,
>

let useSetIsBetaUserMutation: unit => ReactQuery.variableMutationResult<bool, unit>
let useSetHidePostViewCountsMutation: unit => ReactQuery.variableMutationResult<bool, unit>

let useSetVerificationPrefsMutation: unit => ReactQuery.variableMutationResult<
  BskyPreferences.verificationPrefs,
  unit,
>
