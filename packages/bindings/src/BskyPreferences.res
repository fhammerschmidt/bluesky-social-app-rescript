type interestsInput = {tags: array<string>}

@module("@bsky/sdk")
external setInterestsPref: RescriptAtproto.Client.method<interestsInput, unknown> =
  "setInterestsPref"

@module("@bsky/sdk")
external removeNuxs: RescriptAtproto.Client.method<array<string>, unknown> = "removeNuxs"

@module("@bsky/sdk")
external overwriteSavedFeeds: RescriptAtproto.Client.method<
  array<RescriptAtproto.SavedFeed.write>,
  unit,
> = "overwriteSavedFeeds"

@module("@bsky/sdk/utils")
external nuxSchema: ZodSchema.t = "nuxSchema"

@module("@bsky/sdk")
external upsertNux: RescriptAtproto.Client.method<dict<unknown>, unknown> = "upsertNux"

type declaredAge = {isOverAge18: bool, isOverAge16: bool, isOverAge13: bool}
type liveEventPreferences = {hideAllFeeds: bool, hiddenFeedIds: array<string>}

type feedViewPreference = {
  hideReplies: bool,
  hideRepliesByUnfollowed: bool,
  hideRepliesByLikeCount: float,
  hideReposts: bool,
  hideQuotePosts: bool,
  @as("lab_mergeFeedEnabled") mergeFeedEnabled?: bool,
}

type threadViewPreference = {sort: string, @as("lab_treeViewEnabled") treeViewEnabled?: bool}
type interestsPreference = {tags: array<string>, updatedAt?: string}
type progressGuide
type nux

type appState = {
  queuedNudges: array<string>,
  activeProgressGuide: option<progressGuide>,
  nuxs: array<nux>,
  isBetaUser?: bool,
  hidePostViewCounts?: bool,
}

type postInteractionSettings = {
  threadgateAllowRules: option<array<dict<unknown>>>,
  postgateEmbeddingRules: Nullable.t<array<dict<unknown>>>,
}

type verificationPrefs = {hideBadges: bool}

type preferences = {
  birthDate: Nullable.t<Date.t>,
  declaredAge: Nullable.t<declaredAge>,
  liveEventPreferences: liveEventPreferences,
  savedFeeds: array<RescriptAtproto.SavedFeed.t>,
  feedViewPrefs: dict<feedViewPreference>,
  threadViewPrefs: Nullable.t<threadViewPreference>,
  moderationPrefs: SdkModerationTypes.fullPrefs,
  interests: interestsPreference,
  bskyAppState: appState,
  postInteractionSettings: postInteractionSettings,
  verificationPrefs: verificationPrefs,
}

@module("@bsky/sdk")
external getPreferences: RescriptAtproto.Client.method<unit, preferences> = "getPreferences"

// Initial account preferences set a real Date value.
type personalDetails = {birthDate: Date.t}

@module("@bsky/sdk")
external setPersonalDetails: RescriptAtproto.Client.method<personalDetails, unit> =
  "setPersonalDetails"

type contentLabel = {
  key: string,
  value: SdkModerationTypes.labelPreference,
  labelerDid: option<string>,
}

type feedViewPatch = {
  hideReplies?: bool,
  hideRepliesByUnfollowed?: bool,
  hideRepliesByLikeCount?: float,
  hideReposts?: bool,
  hideQuotePosts?: bool,
  @as("lab_mergeFeedEnabled") mergeFeedEnabled?: bool,
}

type feedViewUpdate = {...feedViewPatch, feed: string}
type threadViewPatch = {sort?: string, @as("lab_treeViewEnabled") treeViewEnabled?: bool}
type addFeed = {@as("type") kind: [#feed | #list | #timeline], value: string, pinned: bool}

@module("@bsky/sdk")
external setContentLabelPref: RescriptAtproto.Client.method<contentLabel, unit> =
  "setContentLabelPref"

@module("@bsky/sdk")
external setAdultContentEnabled: RescriptAtproto.Client.method<bool, unit> =
  "setAdultContentEnabled"

@module("@bsky/sdk")
external setFeedViewPrefs: RescriptAtproto.Client.method<feedViewUpdate, unit> = "setFeedViewPrefs"

@module("@bsky/sdk")
external setThreadViewPrefs: RescriptAtproto.Client.method<threadViewPatch, unit> =
  "setThreadViewPrefs"

@module("@bsky/sdk")
external overwriteSavedFeedRecords: RescriptAtproto.Client.method<
  array<RescriptAtproto.SavedFeed.t>,
  unit,
> = "overwriteSavedFeeds"

@module("@bsky/sdk")
external addSavedFeeds: RescriptAtproto.Client.method<
  array<addFeed>,
  array<RescriptAtproto.SavedFeed.t>,
> = "addSavedFeeds"

@module("@bsky/sdk")
external removeSavedFeeds: RescriptAtproto.Client.method<array<string>, unit> = "removeSavedFeeds"

@module("@bsky/sdk")
external updateSavedFeeds: RescriptAtproto.Client.method<array<RescriptAtproto.SavedFeed.t>, unit> =
  "updateSavedFeeds"

@module("@bsky/sdk")
external upsertMutedWords: RescriptAtproto.Client.method<
  array<SdkModerationTypes.mutedWord>,
  unit,
> = "upsertMutedWords"

@module("@bsky/sdk")
external updateMutedWord: RescriptAtproto.Client.method<SdkModerationTypes.mutedWord, unit> =
  "updateMutedWord"

@module("@bsky/sdk")
external removeMutedWord: RescriptAtproto.Client.method<SdkModerationTypes.mutedWord, unit> =
  "removeMutedWord"

@module("@bsky/sdk")
external removeMutedWords: RescriptAtproto.Client.method<
  array<SdkModerationTypes.mutedWord>,
  unit,
> = "removeMutedWords"

@module("@bsky/sdk")
external queueNudges: RescriptAtproto.Client.method<array<string>, unit> = "queueNudges"

@module("@bsky/sdk")
external dismissNudges: RescriptAtproto.Client.method<array<string>, unit> = "dismissNudges"

@module("@bsky/sdk")
external setActiveProgressGuide: RescriptAtproto.Client.method<option<progressGuide>, unit> =
  "setActiveProgressGuide"

@module("@bsky/sdk")
external setIsBetaUser: RescriptAtproto.Client.method<bool, unit> = "setIsBetaUser"

@module("@bsky/sdk")
external setHidePostViewCounts: RescriptAtproto.Client.method<bool, unit> = "setHidePostViewCounts"

@module("@bsky/sdk")
external setVerificationPrefs: RescriptAtproto.Client.method<verificationPrefs, unit> =
  "setVerificationPrefs"

@module("@bsky/sdk")
external addLabeler: RescriptAtproto.Client.method<string, unit> = "addLabeler"

@module("@bsky/sdk")
external removeLabeler: RescriptAtproto.Client.method<string, unit> = "removeLabeler"

type postInteractionSettingsUpdate = {
  threadgateAllowRules: option<array<dict<unknown>>>,
  postgateEmbeddingRules: array<dict<unknown>>,
}

@module("@bsky/sdk")
external setPostInteractionSettings: RescriptAtproto.Client.method<
  postInteractionSettingsUpdate,
  unit,
> = "setPostInteractionSettings"
