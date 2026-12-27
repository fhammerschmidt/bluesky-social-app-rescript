// The SDK retains the complete open response; query data adds the legacy recId alias.
type profile = ProfileModeration.view
type actorData = {actors: array<profile>, recIdStr?: string, recId?: string}
type recIdOverride = {recId: option<string>}
external responseFromFields: dict<unknown> => actorData = "%identity"
type preferences
type preferenceQuery = {data: option<preferences>}

@module("#/state/queries/preferences")
external usePreferences: unit => preferenceQuery = "usePreferencesQuery"

@module("#/state/preferences/languages")
external getContentLanguages: unit => array<string> = "getContentLanguages"

@module("#/lib/api/feed/utils")
external aggregateUserInterests: option<preferences> => string = "aggregateUserInterests"

@module("#/lib/api/feed/utils")
external createBskyTopicsHeader: string => dict<string> = "createBskyTopicsHeader"

@module("#/state/queries") @scope(("STALE", "MINUTES")) external threeMinutes: float = "THREE"
@module("#/logger") @scope("logger") external debug: string => unit = "debug"

let headers = interests => {
  let contentLangs = getContentLanguages()->Array.join(",")
  dict{...createBskyTopicsHeader(interests()), "Accept-Language": contentLangs}
}

let aliasRecId = (data: actorData, message) => {
  if !JsValue.isTruthy(data.recIdStr) {
    debug(message)
  }
  if AppEnv.isWeb {
    let fields = dict{}
    JsObject.copyOwnEnumerableTo(fields, data)
    JsObject.defineProperty(
      fields,
      JsObject.String("recId"),
      {
        value: JsValue.toUnknown(data.recIdStr),
        enumerable: true,
        configurable: true,
        writable: true,
      },
    )->ignore
    responseFromFields(fields)
  } else {
    JsObject.copyWithOverrides(data, ({recId: data.recIdStr}: recIdOverride))
  }
}

type discoverParams = {limit: float}
type categoryParams = {category: option<string>, limit: float}

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external discover: RescriptAtproto.Client.method<discoverParams, actorData> =
  "getSuggestedUsersForDiscover"

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external explore: RescriptAtproto.Client.method<categoryParams, actorData> =
  "getSuggestedUsersForExplore"

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external seeMore: RescriptAtproto.Client.method<categoryParams, actorData> =
  "getSuggestedUsersForSeeMore"

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external onboarding: RescriptAtproto.Client.method<categoryParams, actorData> =
  "getSuggestedOnboardingUsers"

let limitOr = (limit, fallback) =>
  switch limit {
  | Some(value) if JsValue.isTruthy(value) => value
  | _ => fallback
  }

let optionalCategory = (value: option<Null.t<string>>) => value->Option.flatMap(Null.toOption)

// Native lazy cache traversal reads each response only when iteration reaches it.
let matchingProfiles = (profiles, did) =>
  NativeControl.flatMapGenerator(
    () => profiles()->Array.asIterable,
    profile => (ProfileModeration.did(profile) === did ? [profile] : [])->Array.asIterable,
  )

let findAllProfiles = (queryClient, root, did) =>
  NativeControl.generate(() =>
    NativeControl.flatMapGenerator(
      () => {
        let entries: array<(ReactQuery.queryKey, Nullable.t<actorData>)> =
          queryClient->ReactQuery.getQueriesData({queryKey: [root]})
        entries->Array.asIterable
      },
      ((_, response)) =>
        switch response {
        | Nullable.Value(response) => matchingProfiles(() => response.actors, did)
        | _ => []->Array.asIterable
        },
    )
  )
