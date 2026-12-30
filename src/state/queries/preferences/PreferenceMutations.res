module Client = RescriptAtproto.Client
module SavedFeed = RescriptAtproto.SavedFeed
module Prefs = BskyPreferences

let invalidate = queryClient =>
  ReactQuery.invalidateQueries(queryClient, {queryKey: PreferenceQueries.preferencesQueryKey})

let useMappedMutation = (method, mapInput) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.usePdsClient()
  ReactQuery.useMutationWithVariables({
    mutationFn: async input => {
      let _ = await client->Client.call(method, mapInput(input))
      await invalidate(queryClient)
    },
  })
}

let usePreferenceMutation = method => useMappedMutation(method, value => value)

type clearPrefs = {preferences: array<unit>}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external putPreferences: Client.method<clearPrefs, unit> = "putPreferences"

let useClearPreferencesMutation = () => useMappedMutation(putPreferences, () => {preferences: []})

type labelInput = {
  label: string,
  visibility: SdkModerationTypes.labelPreference,
  labelerDid?: string,
}

type visibilityMetric = {preference: SdkModerationTypes.labelPreference}

@send
external metricVisibility: (
  PostUi.analytics,
  @as("moderation:changeLabelPreference") _,
  visibilityMetric,
) => unit = "metric"

let labelUpdate = ({label, visibility, ?labelerDid}: labelInput): Prefs.contentLabel => {
  key: label,
  value: visibility,
  labelerDid,
}

let usePreferencesSetContentLabelMutation = () => {
  let analytics = PostUi.useAnalytics()
  let client = ListQueryContext.usePdsClient()
  let queryClient = ReactQuery.useQueryClient()
  ReactQuery.useMutationWithVariables({
    mutationFn: async input => {
      let update = labelUpdate(input)
      await client->Client.call(Prefs.setContentLabelPref, update)
      analytics->metricVisibility({preference: update.value})
      await invalidate(queryClient)
    },
  })
}

let useSetContentLabelMutation = () => useMappedMutation(Prefs.setContentLabelPref, labelUpdate)

type adultInput = {enabled: bool}

let usePreferencesSetAdultContentMutation = () =>
  useMappedMutation(Prefs.setAdultContentEnabled, ({enabled}: adultInput) => enabled)

// The SDK preference patch accepts additional fields. Preserve them in the
// native/web object spread and allow a supplied feed key to override home,
// exactly as the original foreign object boundary did.
external asFeedUpdate: dict<unknown> => Prefs.feedViewUpdate = "%identity"

let feedUpdate = (patch: Prefs.feedViewPatch) => {
  let base = dict{"feed": JsValue.toUnknown("home")}
  if AppEnv.isWeb {
    JsObject.copyOwnEnumerableTo(base, patch)
    asFeedUpdate(base)
  } else {
    asFeedUpdate(JsObject.copyWithOverrides(base, patch))
  }
}

let useSetFeedViewPreferencesMutation = () => useMappedMutation(Prefs.setFeedViewPrefs, feedUpdate)

type threadCallbacks = {
  onSuccess?: (unit, Prefs.threadViewPatch) => unit,
  onError?: JsPromise.reason => unit,
}

let useSetThreadViewPreferencesMutation = ({?onSuccess, ?onError}: threadCallbacks) => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.usePdsClient()
  ReactQuery.useOptionalResultCallbacksMutation({
    mutationRun: async patch => {
      await client->Client.call(Prefs.setThreadViewPrefs, patch)
      await invalidate(queryClient)
    },
    mutationSuccess: onSuccess,
    mutationFailure: onError,
  })
}

let useOverwriteSavedFeedsMutation = () => usePreferenceMutation(Prefs.overwriteSavedFeedRecords)
let useAddSavedFeedsMutation = () => usePreferenceMutation(Prefs.addSavedFeeds)
type removeFeed = {id: string}

let useRemoveFeedMutation = () =>
  useMappedMutation(Prefs.removeSavedFeeds, ({id}: removeFeed) => [id])

type replaceFeeds = {forYouFeedConfig: option<SavedFeed.t>, discoverFeedConfig: option<SavedFeed.t>}
@module("#/lib/constants") external prodDefaultFeed: string => string = "PROD_DEFAULT_FEED"

let useReplaceForYouWithDiscoverFeedMutation = () => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.usePdsClient()
  ReactQuery.useMutationWithVariables({
    mutationFn: async ({forYouFeedConfig, discoverFeedConfig}: replaceFeeds) => {
      switch forYouFeedConfig {
      | Some(feed) => await client->Client.call(Prefs.removeSavedFeeds, [SavedFeed.id(feed)])
      | None => ()
      }
      switch discoverFeedConfig {
      | None =>
        let _ = await client->Client.call(
          Prefs.addSavedFeeds,
          [
            {
              kind: #feed,
              value: prodDefaultFeed("whats-hot"),
              pinned: true,
            },
          ],
        )
      | Some(feed) =>
        await client->Client.call(Prefs.updateSavedFeeds, [SavedFeed.withPinned(feed, true)])
      }
      await invalidate(queryClient)
    },
  })
}

let useUpdateSavedFeedsMutation = () => usePreferenceMutation(Prefs.updateSavedFeeds)
let useUpsertMutedWordsMutation = () => usePreferenceMutation(Prefs.upsertMutedWords)
let useUpdateMutedWordMutation = () => usePreferenceMutation(Prefs.updateMutedWord)
let useRemoveMutedWordMutation = () => usePreferenceMutation(Prefs.removeMutedWord)
let useRemoveMutedWordsMutation = () => usePreferenceMutation(Prefs.removeMutedWords)

@unboxed type nudges = Single(string) | Many(array<string>)

let nudgeNames = value =>
  switch value {
  | Single(name) => [name]
  | Many(names) => names
  }

let useQueueNudgesMutation = () => useMappedMutation(Prefs.queueNudges, nudgeNames)
let useDismissNudgesMutation = () => useMappedMutation(Prefs.dismissNudges, nudgeNames)
let useSetActiveProgressGuideMutation = () => usePreferenceMutation(Prefs.setActiveProgressGuide)
let useSetIsBetaUserMutation = () => usePreferenceMutation(Prefs.setIsBetaUser)
let useSetHidePostViewCountsMutation = () => usePreferenceMutation(Prefs.setHidePostViewCounts)

let useSetVerificationPrefsMutation = () => {
  let analytics = PostUi.useAnalytics()
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.usePdsClient()
  ReactQuery.useMutationWithVariables({
    mutationFn: async prefs => {
      await client->Client.call(Prefs.setVerificationPrefs, prefs)
      PostUi.metricEvent(
        analytics,
        prefs.hideBadges
          ? MetricEvent.verificationSettingsHideBadges
          : MetricEvent.verificationSettingsUnHideBadges,
        {},
      )
      await invalidate(queryClient)
    },
  })
}
