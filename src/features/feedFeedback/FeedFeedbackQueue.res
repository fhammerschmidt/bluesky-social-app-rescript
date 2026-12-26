// Open SDK interaction records retain their raw identity, including unknown
// fields. Optional lexicon values may be absent, null, or undefined.
type interaction = {
  item: Nullable.t<RescriptAtproto.Identifiers.uriString>,
  event: Nullable.t<string>,
  feedContext: Nullable.t<string>,
  reqId: Nullable.t<string>,
  payload?: unknown,
}

@get external event: interaction => Nullable.t<string> = "event"
@get external item: interaction => Nullable.t<RescriptAtproto.Identifiers.uriString> = "item"
@get external feedContext: interaction => Nullable.t<string> = "feedContext"
@get external reqId: interaction => Nullable.t<string> = "reqId"
@get external payload: interaction => Nullable.t<unknown> = "payload"

@module("#/lib/constants") external prodFeeds: array<string> = "PROD_FEEDS"
@module("#/lib/constants") external stagingFeeds: array<string> = "STAGING_FEEDS"
@module("#/lib/constants") external trendingDid: string = "TRENDING_DID"
let \"FEEDBACK_FEEDS" = Array.concat(prodFeeds, stagingFeeds)

let \"THIRD_PARTY_ALLOWED_INTERACTIONS" = Set.fromArray([
  Nullable.make("app.bsky.feed.defs#requestLess"),
  Nullable.make("app.bsky.feed.defs#requestMore"),
  Nullable.make("app.bsky.feed.defs#interactionLike"),
  Nullable.make("app.bsky.feed.defs#interactionQuote"),
  Nullable.make("app.bsky.feed.defs#interactionReply"),
  Nullable.make("app.bsky.feed.defs#interactionRepost"),
  Nullable.make("app.bsky.feed.defs#interactionFollow"),
  Nullable.make("app.bsky.feed.defs#interactionSeen"),
])

let isDiscoverFeed = feed =>
  switch feed {
  | Nullable.Value(feed) if JsValue.isTruthy(feed) => \"FEEDBACK_FEEDS"->Array.includes(feed)
  | _ => false
  }

let isTrendingFeed = feed =>
  switch feed {
  | Nullable.Value(feed) if JsValue.isTruthy(feed) =>
    feed->String.startsWith(`feedgen|at://${trendingDid}/`)
  | _ => false
  }

// The existing predicate reads the open event/payload fields of the actual
// original interaction, without reconstructing the object.
@module("#/lib/media/video/videoFeedFeedback")
external isVideoWatch: interaction => bool = "isVideoWatchInteraction"

let isInteractionAllowed = (feed, interaction, isVideoWatchAllowed) => {
  if !JsValue.isTruthy(event(interaction)) {
    false
  } else {
    let official = isDiscoverFeed(Nullable.make(feed)) || isTrendingFeed(Nullable.make(feed))
    if isVideoWatch(interaction) {
      official && isVideoWatchAllowed()
    } else {
      official || \"THIRD_PARTY_ALLOWED_INTERACTIONS"->Set.has(event(interaction))
    }
  }
}

// Typed views retain the raw JS null/undefined checks and native JSON array
// serialization, including the payload which distinguishes watch segments.
let orEmpty = value =>
  switch value {
  | Nullable.Value(value) => value
  | _ => ""
  }

let toKey = interaction =>
  JsObject.stringify(
    JsValue.toUnknown((
      item(interaction),
      event(interaction),
      orEmpty(feedContext(interaction)),
      orEmpty(reqId(interaction)),
      switch payload(interaction) {
      | Nullable.Value(value) => value
      | _ => JsValue.toUnknown(Null.null)
      },
    )),
  )

type queue = {
  isAllowed: interaction => bool,
  enqueue: (interaction, bool) => unit,
  flush: unit => unit,
  attach: unit => unit,
  detach: unit => unit,
}

let create = (~isAllowed, ~send) => {
  // Re-adding a duplicate moves it to the end of the batch, preserving toggle order.
  let pending = Map.make()
  let attached = ref(true)
  let sendNow = () => {
    let interactions =
      (pending->Map.values :> Iterable.t<interaction>)
      ->Array.fromIterable
      ->JsArray.filter(isAllowed)
    pending->Map.clear
    if interactions->JsArray.rawLength > 0.0 {
      send(interactions)->ignore
    }
  }
  let sendThrottled = Throttle.make(sendNow, 10e3, {leading: false, trailing: true})
  let flush = () => {
    Throttle.cancel(sendThrottled)
    sendNow()
  }
  {
    isAllowed,
    enqueue: (interaction, immediate) => {
      let key = toKey(interaction)
      pending->Map.delete(key)->ignore
      pending->Map.set(key, interaction)
      if immediate || !attached.contents {
        flush()
      } else {
        sendThrottled()
      }
    },
    flush,
    attach: () => attached := true,
    detach: () => {
      attached := false
      flush()
    },
  }
}

type stats = {
  mutable clickthroughCount: float,
  mutable engagedCount: float,
  mutable seenCount: float,
}

let createStats = () => {clickthroughCount: 0.0, engagedCount: 0.0, seenCount: 0.0}

let aggregate = (stats, interactions: array<interaction>) => {
  for interaction of interactions {
    switch event(interaction) {
    | Nullable.Value(
        "app.bsky.feed.defs#clickthroughAuthor"
        | "app.bsky.feed.defs#clickthroughEmbed"
        | "app.bsky.feed.defs#clickthroughItem"
        | "app.bsky.feed.defs#clickthroughReposter",
      ) =>
      stats.clickthroughCount = stats.clickthroughCount + 1.0
    | Nullable.Value(
        "app.bsky.feed.defs#interactionLike"
        | "app.bsky.feed.defs#interactionQuote"
        | "app.bsky.feed.defs#interactionReply"
        | "app.bsky.feed.defs#interactionRepost"
        | "app.bsky.feed.defs#interactionShare",
      ) =>
      stats.engagedCount = stats.engagedCount + 1.0
    | Nullable.Value("app.bsky.feed.defs#interactionSeen") =>
      stats.seenCount = stats.seenCount + 1.0
    | _ => ()
    }
  }
}
