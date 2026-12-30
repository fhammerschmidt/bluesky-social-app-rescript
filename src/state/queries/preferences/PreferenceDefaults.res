module Prefs = BskyPreferences

type response = {
  mutable birthDate: option<JsDate.value>,
  moderationPrefs: SdkModerationTypes.fullPrefs,
  feedViewPrefs: Prefs.feedViewPreference,
  threadViewPrefs: Prefs.threadViewPreference,
  userAge: option<float>,
  interests: Prefs.interestsPreference,
  savedFeeds: array<RescriptAtproto.SavedFeed.t>,
  bskyAppState: Prefs.appState,
  postInteractionSettings: Prefs.postInteractionSettings,
  verificationPrefs: Prefs.verificationPrefs,
  liveEventPreferences: Prefs.liveEventPreferences,
  declaredAge?: Null.t<Prefs.declaredAge>,
}

// Keep shared defaults independent of the preference query/moderation providers
// so their module initialization cannot re-enter an incomplete export.
// The logged-out policy is stricter than the SDK's default for logged-in users.
let loggedOutLabels =
  SdkModeration.defaultLabelSettings
  ->Dict.toArray
  ->Array.map(((key, _)) => (key, #hide))
  ->Dict.fromArray

let homeFeed: Prefs.feedViewPreference = {
  hideReplies: false,
  hideRepliesByUnfollowed: true, // Legacy, ignored
  hideRepliesByLikeCount: 0., // Legacy, ignored
  hideReposts: false,
  hideQuotePosts: false,
  mergeFeedEnabled: false,
}

let threadView: Prefs.threadViewPreference = {sort: "hotness", treeViewEnabled: false}

// Preserve the default SDK record's own undefined beta field.
@inline(never)
let appState = (isBetaUser: option<bool>): Prefs.appState => {
  queuedNudges: [],
  activeProgressGuide: None,
  nuxs: [],
  ?isBetaUser,
}

let loggedOut: response = {
  birthDate: Some(JsDate.Date(Date.fromString("2022-11-17"))), // TODO(pwi)
  moderationPrefs: {
    adultContentEnabled: false,
    labels: loggedOutLabels,
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
  feedViewPrefs: homeFeed,
  threadViewPrefs: threadView,
  userAge: Some(13.), // TODO(pwi)
  interests: {tags: []},
  savedFeeds: [],
  bskyAppState: appState(None),
  postInteractionSettings: {threadgateAllowRules: None, postgateEmbeddingRules: Nullable.make([])},
  verificationPrefs: {hideBadges: false},
  liveEventPreferences: {hideAllFeeds: false, hiddenFeedIds: []},
}

// Retain the existing TypeScript directory API until its callers are migrated.
let \"DEFAULT_LOGGED_OUT_LABEL_PREFERENCES" = loggedOutLabels
let \"DEFAULT_HOME_FEED_PREFS" = homeFeed
let \"DEFAULT_THREAD_VIEW_PREFS" = threadView
let \"DEFAULT_LOGGED_OUT_PREFERENCES" = loggedOut
