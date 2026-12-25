module Client = RescriptAtproto.Client
module Queue = FeedFeedbackQueue
module Ids = RescriptAtproto.Identifiers

// Keep the public shared set/array references, not copies.
let \"FEEDBACK_FEEDS" = Queue.\"FEEDBACK_FEEDS"
let \"THIRD_PARTY_ALLOWED_INTERACTIONS" = Queue.\"THIRD_PARTY_ALLOWED_INTERACTIONS"
let isDiscoverFeed = Queue.isDiscoverFeed
let isTrendingFeed = Queue.isTrendingFeed

type viewContext = [#feed | #thread]

@tag("type")
type unspeccedPayload =
  | @as("save") Save({})
  | @as("unsave") Unsave({})
  | @as("hide") Hide({})
  | @as("blockAuthor") BlockAuthor({})
  | @as("muteAuthor") MuteAuthor({})
  | @as("unmuteAuthor") UnmuteAuthor({})
  | @as("report") Report({reason?: string})
  | @as("videoWatch")
  VideoWatch({
      durationMs: float,
      playbackSessionId: string,
      segmentIndex: float,
      loop: float,
      muted: bool,
      fullscreen: bool,
      autoplay: bool,
      context: VideoFeedFeedback.context,
      endReason: VideoAnalytics.endReason,
      videoDurationMs?: float,
    })

type unspeccedProps = {
  item: Nullable.t<Ids.uriString>,
  feedContext: Nullable.t<string>,
  reqId: Nullable.t<string>,
  payload: unspeccedPayload,
}

@obj
external withPayload: (
  ~item: Nullable.t<Ids.uriString>,
  ~event: string,
  ~feedContext: Nullable.t<string>,
  ~reqId: Nullable.t<string>,
  ~payload: unspeccedPayload,
) => Queue.interaction = ""

let unspeccedInteraction = ({item, feedContext, reqId, payload}: unspeccedProps) =>
  withPayload(
    ~item,
    ~event="app.bsky.feed.defs#interactionUnspecced",
    ~feedContext,
    ~reqId,
    ~payload,
  )

type state = {
  enabled: bool,
  onItemSeen: PostFeedRows.feedRow => unit,
  sendInteraction: Queue.interaction => unit,
  sendVideoWatch?: VideoFeedFeedback.interaction => unit,
  feedDescriptor: Nullable.t<string>,
  feedSourceInfo: Nullable.t<FeedSourceInfo.t>,
}

let stateContext: React.Context.t<state> = React.createContext({
  enabled: false,
  onItemSeen: _ => (),
  sendInteraction: _ => (),
  feedDescriptor: Nullable.undefined,
  feedSourceInfo: Nullable.undefined,
})

ReactState.setContextDisplayName(stateContext, "FeedFeedbackContext")

type analytics
type loggerParent
type loggerContext
type logger
type metricData = {count: float, feed: string}
@module("#/analytics") external useAnalytics: unit => analytics = "useAnalytics"
@get external logger: analytics => loggerParent = "logger"
@get external loggerContext: loggerParent => loggerContext = "Context"
@get external feedbackContext: loggerContext => string = "FeedFeedback"
@send external useChild: (loggerParent, string) => logger = "useChild"
@send external debug: (logger, string) => unknown = "debug"
@send external metric: (analytics, string, metricData) => unknown = "metric"

@module("#/state/session")
external useFirstPartyProxyClient: unit => Client.t = "useFirstPartyProxyClient"

@module("#/state/session")
external useThirdPartyProxyClient: unit => Client.t = "useThirdPartyProxyClient"

@module("#/state/session")
external useIsCurrentSessionClient: unit => Client.t => bool = "useIsCurrentSessionClient"

@module("#/lib/constants") external feedgenDids: array<string> = "BSKY_FEEDGEN_DIDS"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

type sendParams = {interactions: array<dict<unknown>>, feed: Nullable.t<string>}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external sendInteractions: Client.method<sendParams, unknown> = "sendInteractions"

// Both lexicon interaction representations are the exact same JS records:
// the watch tag is a string and its typed payload is an open SDK payload.
// Preserve the raw object and its identity rather than rebuilding the record.
external watchInteraction: VideoFeedFeedback.interaction => Queue.interaction = "%identity"

type coreProps = {
  feedUri: Nullable.t<string>,
  feedDid: Nullable.t<string>,
  enabled: bool,
  viewContext: viewContext,
}

type core = {
  enabled: bool,
  sendInteraction: Queue.interaction => unit,
  sendVideoWatch: VideoFeedFeedback.interaction => unit,
}

@get external coreUri: coreProps => Nullable.t<string> = "feedUri"
@get external coreDid: coreProps => Nullable.t<string> = "feedDid"
@get external coreEnabled: coreProps => bool = "enabled"
@get external coreViewContext: coreProps => viewContext = "viewContext"

let useFeedFeedbackCore = (props: coreProps): core => {
  let feedUri = coreUri(props)
  let proxyDid = coreDid(props)
  let isEnabled = coreEnabled(props)
  let viewContext = coreViewContext(props)
  let analytics = useAnalytics()
  let logger = logger(analytics)->useChild(feedbackContext(loggerContext(logger(analytics))))
  let firstPartyClient = useFirstPartyProxyClient()
  let thirdPartyClient = useThirdPartyProxyClient()
  // Only trusted first-party feed generators receive device/session identifiers.
  let client = switch proxyDid {
  | Nullable.Value(did)
    if JsValue.isTruthy(did) && feedgenDids->Array.includes(did) => firstPartyClient
  | _ => thirdPartyClient
  }
  let enabled =
    JsValue.isTruthy(isEnabled) && JsValue.isTruthy(feedUri) && JsValue.isTruthy(proxyDid)
  let feedDescriptor = switch feedUri {
  | Nullable.Value(uri) if JsValue.isTruthy(uri) => Nullable.make(`feedgen|${uri}`)
  | _ => Nullable.undefined
  }
  let history = React.useRef(WeakSet.make())

  let flushStats = useNonReactiveCallback((stats: Queue.stats, feed) => {
    if stats.clickthroughCount > 0.0 {
      analytics->metric("feed:clickthrough", {count: stats.clickthroughCount, feed})->ignore
      stats.clickthroughCount = 0.0
    }
    if stats.engagedCount > 0.0 {
      analytics->metric("feed:engaged", {count: stats.engagedCount, feed})->ignore
      stats.engagedCount = 0.0
    }
    if stats.seenCount > 0.0 {
      analytics->metric("feed:seen", {count: stats.seenCount, feed})->ignore
      stats.seenCount = 0.0
    }
  })
  let logFlushed = useNonReactiveCallback(() => logger->debug("flushed"))
  // A watch segment must still belong to the currently signed-in client when
  // sent, including late arrivals after route changes, logout or account switch.
  let isCurrentSessionClient = useIsCurrentSessionClient()
  let queue = ReactState.useMemo9(() => {
    switch (enabled, feedDescriptor, proxyDid) {
    | (true, Nullable.Value(feed), Nullable.Value(did))
      if JsValue.isTruthy(feed) && JsValue.isTruthy(did) =>
      let stats = Queue.createStats()
      let throttledFlushStats = Throttle.make(
        () => flushStats(stats, feed),
        45e3,
        {leading: true, trailing: true},
      )
      Nullable.make(
        Queue.create(
          ~isAllowed=interaction =>
            Queue.isInteractionAllowed(feed, interaction, () => isCurrentSessionClient(client)),
          ~send=interactions => {
            // Native object spread preserves the original enumerable fields,
            // including unknown properties/symbols, and appends the view context.
            client
            ->Client.callWithService(
              sendInteractions,
              {
                interactions: interactions->JsArray.map(interaction => {
                  let fields = JsObject.omitOwnEnumerable(interaction, [])
                  JsObject.defineProperty(
                    fields,
                    JsObject.String("viewContext"),
                    {
                      value: JsValue.toUnknown(viewContext),
                      enumerable: true,
                      configurable: true,
                      writable: true,
                    },
                  )->ignore
                  fields
                }),
                feed: feedUri,
              },
              {service: `${did}#bsky_fg`},
            )
            ->JsPromise.catchRaw(_ => ())
            ->ignore
            Queue.aggregate(stats, interactions)
            throttledFlushStats()
            logFlushed()->ignore
          },
        ),
      )
    | _ => Nullable.null
    }
  }, (
    enabled,
    client,
    feedUri,
    feedDescriptor,
    proxyDid,
    viewContext,
    isCurrentSessionClient,
    flushStats,
    logFlushed,
  ))

  React.useEffect1(() =>
    switch queue {
    | Nullable.Value(queue) =>
      queue.attach()
      let subscription = NativeApi.AppState.addChangeListener(state => {
        if state == #background {
          queue.flush()
        }
      })
      Some(
        () => {
          subscription->NativeApi.AppState.remove
          queue.detach()
        },
      )
    | _ => None
    }
  , [queue])

  let sendInteraction = React.useCallback1(interaction => {
    switch queue {
    | Nullable.Value(queue) if !(history.current->WeakSet.has(interaction)) =>
      history.current->WeakSet.add(interaction)->ignore
      queue.enqueue(interaction, false)
    | _ => ()
    }
  }, [queue])
  let sendVideoWatch = React.useCallback1(interaction => {
    switch queue {
    | Nullable.Value(queue) if queue.isAllowed(watchInteraction(interaction)) =>
      queue.enqueue(
        watchInteraction(interaction),
        VideoFeedFeedback.isFinalVideoWatchSegment(interaction),
      )
    | _ => ()
    }
  }, [queue])
  {enabled, sendInteraction, sendVideoWatch}
}

@get external feedDescriptorRaw: FeedSourceInfo.t => Nullable.t<string> = "feedDescriptor"
@get external acceptsRaw: FeedSourceInfo.t => Nullable.t<bool> = "acceptsInteractions"
@get external feedViewRaw: FeedSourceInfo.t => Nullable.t<RescriptAtproto.FeedView.t> = "view"
@get external feedUriRaw: FeedSourceInfo.t => Nullable.t<string> = "uri"

@module("#/view/com/posts/PostFeed")
external getItemsForFeedback: PostFeedRows.feedRow => array<PostFeedRows.feedback> =
  "getItemsForFeedback"

@get external feedbackItem: PostFeedRows.feedback => PostFeedRows.item = "item"
@get external feedbackContextRaw: PostFeedRows.feedback => Nullable.t<string> = "feedContext"
@get external feedbackReqId: PostFeedRows.feedback => Nullable.t<string> = "reqId"
@get external itemUri: PostFeedRows.item => Nullable.t<Ids.uriString> = "uri"

let optionalDescriptor = feed =>
  switch feed {
  | Nullable.Value(feed) => feedDescriptorRaw(feed)
  | _ => Nullable.undefined
  }

let useFeedFeedback = (feedSourceInfo, hasSession, viewContext): state => {
  let feed = switch feedSourceInfo {
  | Nullable.Value(info) if JsValue.isTruthy(info) && FeedQueries.isFeedSourceFeedInfo(info) =>
    Nullable.make(info)
  | _ => Nullable.undefined
  }
  let isDiscover = isDiscoverFeed(optionalDescriptor(feed))
  let acceptsInteractions =
    isDiscover ||
    switch feed {
    | Nullable.Value(feed) => JsValue.isTruthy(acceptsRaw(feed))
    | _ => false
    }
  let feedUri = switch feed {
  | Nullable.Value(feed) => feedUriRaw(feed)
  | _ => Nullable.undefined
  }
  let feedDid = switch feed {
  | Nullable.Value(feed) =>
    switch feedViewRaw(feed) {
    | Nullable.Value(view) => Nullable.make(RescriptAtproto.FeedView.did(view))
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }
  let {enabled, sendInteraction, sendVideoWatch} = useFeedFeedbackCore({
    feedUri,
    feedDid,
    enabled: acceptsInteractions && hasSession,
    viewContext,
  })
  // Slice item identity belongs to a feed (re)fetch, not an individual render.
  let history = React.useRef(WeakSet.make())
  let onItemSeen = React.useCallback2(feedItem => {
    if enabled {
      let items = getItemsForFeedback(feedItem)
      for feedback of items {
        let postItem = feedbackItem(feedback)
        let feedContext = feedbackContextRaw(feedback)
        let reqId = feedbackReqId(feedback)
        if !(history.current->WeakSet.has(postItem)) {
          history.current->WeakSet.add(postItem)->ignore
          sendInteraction({
            item: itemUri(postItem),
            event: Nullable.make("app.bsky.feed.defs#interactionSeen"),
            feedContext,
            reqId,
          })
        }
      }
    }
  }, (enabled, sendInteraction))
  React.useMemo5(() => {
    enabled,
    onItemSeen,
    sendInteraction,
    sendVideoWatch,
    feedDescriptor: optionalDescriptor(feed),
    feedSourceInfo: typeof(feed) == #object ? feed : Nullable.undefined,
  }, (enabled, onItemSeen, sendInteraction, sendVideoWatch, feed))
}

let \"FeedFeedbackProvider" = React.Context.provider(stateContext)
let useFeedFeedbackContext = () => React.useContext(stateContext)

type via = {uri: string, cid: string}

type feedItem = {
  uri: Nullable.t<Ids.uriString>,
  authorDid: string,
  feedContext: Nullable.t<string>,
  reqId: Nullable.t<string>,
  via: Nullable.t<via>,
}

type repostReason

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external reasonRepost: LexiconBindings.schema<repostReason> = "reasonRepost"

@get external repostUriRaw: repostReason => Nullable.t<string> = "uri"
@get external repostCidRaw: repostReason => Nullable.t<string> = "cid"
@get external repostUri: repostReason => string = "uri"
@get external repostCid: repostReason => string = "cid"

let repostVia = reason =>
  switch LexiconBindings.asType(reasonRepost, reason) {
  | Nullable.Value(reason)
    if JsValue.isTruthy(repostUriRaw(reason)) && JsValue.isTruthy(repostCidRaw(reason)) =>
    Some({uri: repostUri(reason), cid: repostCid(reason)})
  | _ => None
  }

let feedItemContext: React.Context.t<Nullable.t<feedItem>> = React.createContext(Nullable.undefined)
ReactState.setContextDisplayName(feedItemContext, "FeedItemContext")
let \"FeedItemProvider" = React.Context.provider(feedItemContext)

type itemFeedback = {
  item: Nullable.t<feedItem>,
  feedDescriptor: Nullable.t<string>,
  send: Nullable.t<string> => unit,
  sendUnspecced: unspeccedPayload => unit,
}

@get external rawSendInteraction: state => Queue.interaction => unknown = "sendInteraction"
@get external rawStateDescriptor: state => Nullable.t<string> = "feedDescriptor"

let useFeedItemFeedback = (): itemFeedback => {
  let context = useFeedFeedbackContext()
  let sendInteraction = rawSendInteraction(context)
  let feedDescriptor = rawStateDescriptor(context)
  let item = React.useContext(feedItemContext)
  let send = event =>
    switch item {
    | Nullable.Value(value) if JsValue.isTruthy(value) =>
      sendInteraction({
        item: value.uri,
        event,
        feedContext: value.feedContext,
        reqId: value.reqId,
      })->ignore
    | _ => ()
    }
  let sendUnspecced = payload =>
    switch item {
    | Nullable.Value(value) if JsValue.isTruthy(value) =>
      sendInteraction(
        unspeccedInteraction({
          item: value.uri,
          feedContext: value.feedContext,
          reqId: value.reqId,
          payload,
        }),
      )->ignore
    | _ => ()
    }
  {item, feedDescriptor, send, sendUnspecced}
}

@get
external sendVideoWatchRaw: state => Nullable.t<VideoFeedFeedback.interaction => unit> =
  "sendVideoWatch"

@get external itemUriRaw: feedItem => Nullable.t<Ids.uriString> = "uri"
@get external itemUriValue: feedItem => Ids.uriString = "uri"

@obj
external attribution: (
  ~item: Ids.uriString,
  ~feedContext: Nullable.t<string>,
  ~reqId: Nullable.t<string>,
) => VideoFeedFeedback.attribution = ""

@obj
external videoBinding: (
  ~sendVideoWatch: Nullable.t<VideoFeedFeedback.interaction => unit>,
  ~attribution: Nullable.t<VideoFeedFeedback.attribution>,
) => VideoFeedFeedback.binding = ""

let useVideoWatchBinding = (): VideoFeedFeedback.binding => {
  let sendVideoWatch = sendVideoWatchRaw(useFeedFeedbackContext())
  let item = React.useContext(feedItemContext)
  videoBinding(
    ~sendVideoWatch,
    ~attribution=switch item {
    | Nullable.Value(item) if JsValue.isTruthy(itemUriRaw(item)) =>
      Nullable.make(
        attribution(~item=itemUriValue(item), ~feedContext=item.feedContext, ~reqId=item.reqId),
      )
    | _ => Nullable.undefined
    },
  )
}
