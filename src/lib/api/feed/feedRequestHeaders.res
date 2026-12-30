// The current preferences response is owned by the application/SDK. Keep its
// open record identity while reading only the fields used for recommendation requests.
type preferences
type interests = {tags: Nullable.t<array<string>>, updatedAt: Nullable.t<string>}
@get external interests: preferences => interests = "interests"
@get external savedFeeds: preferences => option<array<RescriptAtproto.SavedFeed.t>> = "savedFeeds"
type moderationPrefs = {mutedWords: Nullable.t<array<MutedWords.word>>}
@get external moderationPrefs: preferences => Nullable.t<moderationPrefs> = "moderationPrefs"

@module("#/lib/constants") external blueskyFeedOwnerDids: array<string> = "BSKY_FEED_OWNER_DIDS"

let debugTopics = if AppEnv.isWeb && typeof(BrowserNavigation.globalWindow) != #undefined {
  BrowserLocation.search->Url.params->Url.get("debug_topics")->Null.toOption->Option.getOr("")
} else {
  ""
}

let createBskyTopicsHeader = userInterests =>
  dict{
    "x-atproto-bsky-topics": if JsValue.isTruthy(debugTopics) {
      debugTopics
    } else {
      switch userInterests {
      | Some(interests) if JsValue.isTruthy(interests) => interests
      | _ => ""
      }
    },
  }

let isBlueskyOwnedFeed = feedUri => {
  let uri = RescriptAtproto.AtUri.make(feedUri)
  blueskyFeedOwnerDids->Array.includes(RescriptAtproto.AtUri.host(uri))
}

// Only use the stored service/IP-based location. Never read device GPS data.
let createBskyAppviewHeaders = () => {
  let headers = dict{"x-atproto-bsky-platform": (NativeApi.Platform.os :> string)}
  switch GeolocationStorage.get(["geolocationServiceResponse"]) {
  | Some(location) if JsValue.isTruthy(location) =>
    switch location.GeolocationTypes.countryCode {
    | Some(value) if JsValue.isTruthy(value) =>
      headers->Dict.set("x-atproto-bsky-geo-country", value)
    | _ => ()
    }
    switch location.regionCode {
    | Some(value) if JsValue.isTruthy(value) =>
      headers->Dict.set("x-atproto-bsky-geo-region", value)
    | _ => ()
    }
    switch location.city {
    | Some(value) if JsValue.isTruthy(value) =>
      headers->Dict.set("x-atproto-bsky-geo-city", Url.encodeURIComponent(value))
    | _ => ()
    }
    switch location.ip {
    | Some(value) if JsValue.isTruthy(value) => headers->Dict.set("x-atproto-bsky-geo-ip", value)
    | _ => ()
    }
  | _ => ()
  }
  let timezone =
    ExpoLocalization.getCalendars()
    ->Array.get(0)
    ->Option.flatMap(Nullable.toOption)
    ->Option.flatMap(calendar => ExpoLocalization.timeZone(calendar)->Nullable.toOption)
  switch timezone {
  | Some(zone) if JsValue.isTruthy(zone) => headers->Dict.set("x-atproto-bsky-timezone", zone)
  | _ => ()
  }
  headers
}

let createBskyFeedHeaders = feedUri =>
  isBlueskyOwnedFeed(feedUri) ? createBskyAppviewHeaders() : dict{}

let aggregateUserInterests = preferences => {
  let tags =
    preferences->Option.flatMap(prefs => interests(prefs).tags->Nullable.toOption)->Option.getOr([])
  let updatedAt =
    preferences->Option.flatMap(prefs => interests(prefs).updatedAt->Nullable.toOption)
  let interests = tags->Array.join(",")
  switch updatedAt {
  | Some(updatedAt) if JsValue.isTruthy(updatedAt) => `${interests};${updatedAt}`
  | _ => interests
  }
}

type topicPolicy = NoTopics | Topics(option<string>)

let requestHeaders = (feed, languages, topics) => {
  let headers = createBskyFeedHeaders(feed)
  let headers = switch topics {
  | NoTopics => headers
  | Topics(interests) => ObjectSpread.copyUpdate(headers, () => createBskyTopicsHeader(interests))
  }
  ObjectSpread.copyUpdate(headers, () => dict{"Accept-Language": languages})
}
