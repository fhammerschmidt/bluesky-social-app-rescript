type persistedKeyOptions = {persistedVersion: int}
type key = (string, dict<unit>, persistedKeyOptions)

type response = {
  mutable birthDate: option<JsDate.value>,
  declaredAge: Nullable.t<BskyPreferences.declaredAge>,
  liveEventPreferences: BskyPreferences.liveEventPreferences,
  savedFeeds: array<RescriptAtproto.SavedFeed.t>,
  feedViewPrefs: BskyPreferences.feedViewPreference,
  threadViewPrefs: BskyPreferences.threadViewPreference,
  moderationPrefs: SdkModerationTypes.fullPrefs,
  interests: BskyPreferences.interestsPreference,
  bskyAppState: BskyPreferences.appState,
  postInteractionSettings: BskyPreferences.postInteractionSettings,
  verificationPrefs: BskyPreferences.verificationPrefs,
  userAge: option<float>,
}

let preferencesQueryKey: key
let usePreferencesQuery: unit => ReactQuery.fullQueryResult<response>
