type mutedWord = Bindings.MutedWords.word
type moderationPrefs = {mutedWords: Nullable.t<array<mutedWord>>}

type preferences = {
  moderationPrefs: Nullable.t<moderationPrefs>,
  liveEventPreferences: Nullable.t<Bindings.BskyLiveEvents.preferences>,
}

type query = {data: Nullable.t<preferences>, isLoading: bool}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

@module("#/lib/hooks/useIsBskyTeam") external useIsBskyTeam: unit => bool = "useIsBskyTeam"

@module("#/lib/appState")
external useOnAppStateChange: (
  [#active | #background | #inactive | #unknown | #extension] => unit
) => unit = "useOnAppStateChange"

@module("#/env") external isDev: bool = "IS_DEV"
@module("#/env") external liveEventsUrl: string = "LIVE_EVENTS_URL"
@module("#/storage/hooks/dev-mode") external useDevMode: unit => (bool, bool => unit) = "useDevMode"

// This is the wire shape asserted by the original TS JSON boundary; no
// additional validation or reconstruction is introduced here.
@send external json: Bindings.Fetch.response => promise<Null.t<LiveEventTypes.events>> = "json"

@get external layouts: LiveEventTypes.feed => Nullable.t<LiveEventTypes.layouts> = "layouts"
@get external wide: LiveEventTypes.layouts => Nullable.t<LiveEventTypes.layout> = "wide"
@get external compact: LiveEventTypes.layouts => Nullable.t<LiveEventTypes.layout> = "compact"
@get external title: LiveEventTypes.layout => Nullable.t<string> = "title"
@get external feedTitle: LiveEventTypes.feed => Nullable.t<string> = "title"
@get external feedId: LiveEventTypes.feed => Nullable.t<string> = "id"

type eventPrefsQuery = {data: Bindings.BskyLiveEvents.preferences, isLoading: bool}
