module Client = RescriptAtproto.Client
module Prefs = BskyPreferences

type persistedKeyOptions = {persistedVersion: int}
type key = (string, dict<unit>, persistedKeyOptions)

@module("#/state/queries/util")
external createQueryKey: (string, dict<unit>, persistedKeyOptions) => key = "createQueryKey"

let preferencesQueryKey = createQueryKey("getPreferences", dict{}, {persistedVersion: 1})

type response = {
  mutable birthDate: option<JsDate.value>,
  declaredAge: Nullable.t<Prefs.declaredAge>,
  liveEventPreferences: Prefs.liveEventPreferences,
  savedFeeds: array<RescriptAtproto.SavedFeed.t>,
  feedViewPrefs: Prefs.feedViewPreference,
  threadViewPrefs: Prefs.threadViewPreference,
  moderationPrefs: SdkModerationTypes.fullPrefs,
  interests: Prefs.interestsPreference,
  bskyAppState: Prefs.appState,
  postInteractionSettings: Prefs.postInteractionSettings,
  verificationPrefs: Prefs.verificationPrefs,
  userAge: option<float>,
}

@module("#/state/queries/preferences/const")
external defaultLoggedOut: response = "DEFAULT_LOGGED_OUT_PREFERENCES"

@module("#/state/queries/preferences/const")
external defaultFeedView: Prefs.feedViewPreference = "DEFAULT_HOME_FEED_PREFS"

@module("#/state/queries/preferences/const")
external defaultThreadView: Prefs.threadViewPreference = "DEFAULT_THREAD_VIEW_PREFS"

@module("#/state/queries") @scope(("STALE", "SECONDS")) external fifteenSeconds: float = "FIFTEEN"
@module("#/state/queries") @scope("GCTIME") external gcInfinity: float = "INFINITY"
type structuralSharing = (option<response>, response) => response
@module("#/lib/functions") external replaceEqualDeep: structuralSharing = "replaceEqualDeep"
@module("#/lib/strings/time") external getAge: Date.t => float = "getAge"

type ageAssurance = {
  @as("Access") accessValues: AgeAssuranceTypes.accessValues,
  state: AgeAssuranceTypes.state,
  flags: AgeAssuranceTypes.flags,
}

@module("#/ageAssurance") external useAgeAssurance: unit => ageAssurance = "useAgeAssurance"

// The SDK response and preference extension fields are open JS records. Copy
// their actual enumerable data (including symbols), not a closed record
// reconstruction that discards future SDK fields.
external feedViewFromFields: dict<unknown> => Prefs.feedViewPreference = "%identity"
external threadViewFromFields: dict<unknown> => Prefs.threadViewPreference = "%identity"
external responseFromFields: dict<unknown> => response = "%identity"
external assembledResponse: Prefs.preferences => response = "%identity"

let mergeFeedView = server =>
  if AppEnv.isWeb {
    let fields = dict{}
    JsObject.copyOwnEnumerableTo(fields, defaultFeedView)
    JsObject.copyOwnEnumerableTo(fields, server)
    feedViewFromFields(fields)
  } else {
    JsObject.copyWithOverrides(defaultFeedView, server)
  }

let mergeThreadView = server =>
  if AppEnv.isWeb {
    let fields = dict{}
    JsObject.copyOwnEnumerableTo(fields, defaultThreadView)
    JsObject.copyOwnEnumerableTo(fields, server)
    threadViewFromFields(fields)
  } else {
    JsObject.copyWithOverrides(defaultThreadView, server)
  }

type responseOverrides = {
  savedFeeds: array<RescriptAtproto.SavedFeed.t>,
  feedViewPrefs: Prefs.feedViewPreference,
  threadViewPrefs: Prefs.threadViewPreference,
  userAge: option<float>,
}

let overrides = (server: Prefs.preferences): responseOverrides => {
  savedFeeds: server.savedFeeds->Array.filter(feed =>
    RescriptAtproto.SavedFeed.kind(feed) !== "unknown"
  ),
  // Following used to be called home; only merge that specific feed.
  feedViewPrefs: mergeFeedView(server.feedViewPrefs->Dict.get("home")),
  threadViewPrefs: mergeThreadView(server.threadViewPrefs),
  userAge: server.birthDate->Nullable.toOption->Option.map(getAge),
}

let assemble = server =>
  if AppEnv.isWeb {
    let fields = dict{}
    JsObject.copyOwnEnumerableTo(fields, server)
    JsObject.copyOwnEnumerableTo(fields, overrides(server))
    responseFromFields(fields)
  } else {
    assembledResponse(JsObject.copyWithOverrides(server, overrides(server)))
  }

type moderationOverride = {moderationPrefs: SdkModerationTypes.fullPrefs}

let restrict = (data: response) =>
  if AppEnv.isWeb {
    let fields = dict{}
    JsObject.copyOwnEnumerableTo(fields, data)
    JsObject.copyOwnEnumerableTo(
      fields,
      (
        {
          moderationPrefs: AgeAssuranceUtil.makeAgeRestrictedModerationPrefs(data.moderationPrefs),
        }: moderationOverride
      ),
    )
    responseFromFields(fields)
  } else {
    JsObject.copyWithOverrides(
      data,
      (
        {
          moderationPrefs: AgeAssuranceUtil.makeAgeRestrictedModerationPrefs(data.moderationPrefs),
        }: moderationOverride
      ),
    )
  }

let usePreferencesQuery = () => {
  let client = ListQueryContext.usePdsClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let chatClient = ListQueryContext.useChatClient()
  let assurance = useAgeAssurance()
  let query = ReactQuery.usePersistedSelectedQuery({
    persistedStaleTime: fifteenSeconds,
    persistedSharing: replaceEqualDeep,
    persistedFocus: true,
    persistedKey: preferencesQueryKey,
    persistedGcTime: gcInfinity,
    persistedQuery: async () => {
      if !JsValue.isTruthy(Client.did(client)) {
        defaultLoggedOut
      } else {
        let server = await client->Client.callWithoutParams(Prefs.getPreferences)
        let labelers = server.moderationPrefs.labelers->Array.map(labeler => labeler.did)
        // The SDK read no longer configures labelers as a side effect. Apply
        // current subscriptions to both clients that hydrate moderated content.
        SessionModeration.saveLabelers(Client.did(client)->Nullable.getUnsafe, labelers)
        SessionModeration.applyLabelersToClient(appviewClient, labelers)
        SessionModeration.applyLabelersToClient(chatClient, labelers)
        assemble(server)
      }
    },
    persistedSelect: React.useCallback1(data =>
      if (
        assurance.state.access !== assurance.accessValues.full ||
          assurance.flags.adultContentDisabled
      ) {
        restrict(data)
      } else {
        data
      }
    , [assurance]),
  })
  // Persisted query-cache dates are strings; downstream callers expect Dates.
  switch ReactQuery.fullDataObserved(query) {
  | Nullable.Value(data) =>
    switch data.birthDate {
    | Some(date) if JsValue.isTruthy(date) =>
      data.birthDate = Some(JsDate.Date(JsDate.fromValue(date)))
    | _ => ()
    }
  | _ => ()
  }
  query
}
