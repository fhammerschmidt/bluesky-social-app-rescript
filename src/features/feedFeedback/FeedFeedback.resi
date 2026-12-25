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
  item: Nullable.t<RescriptAtproto.Identifiers.uriString>,
  feedContext: Nullable.t<string>,
  reqId: Nullable.t<string>,
  payload: unspeccedPayload,
}

type state = {
  enabled: bool,
  onItemSeen: PostFeedRows.feedRow => unit,
  sendInteraction: FeedFeedbackQueue.interaction => unit,
  sendVideoWatch?: VideoFeedFeedback.interaction => unit,
  feedDescriptor: Nullable.t<string>,
  feedSourceInfo: Nullable.t<FeedSourceInfo.t>,
}

type coreProps = {
  feedUri: Nullable.t<string>,
  feedDid: Nullable.t<string>,
  enabled: bool,
  viewContext: viewContext,
}

type core = {
  enabled: bool,
  sendInteraction: FeedFeedbackQueue.interaction => unit,
  sendVideoWatch: VideoFeedFeedback.interaction => unit,
}

type via = {uri: string, cid: string}

type feedItem = {
  uri: Nullable.t<RescriptAtproto.Identifiers.uriString>,
  authorDid: string,
  feedContext: Nullable.t<string>,
  reqId: Nullable.t<string>,
  via: Nullable.t<via>,
}

type itemFeedback = {
  item: Nullable.t<feedItem>,
  feedDescriptor: Nullable.t<string>,
  send: Nullable.t<string> => unit,
  sendUnspecced: unspeccedPayload => unit,
}

let \"FEEDBACK_FEEDS": array<string>
let \"THIRD_PARTY_ALLOWED_INTERACTIONS": Set.t<Nullable.t<string>>
let isDiscoverFeed: Nullable.t<string> => bool
let isTrendingFeed: Nullable.t<string> => bool
let unspeccedInteraction: unspeccedProps => FeedFeedbackQueue.interaction
let useFeedFeedbackCore: coreProps => core
let useFeedFeedback: (Nullable.t<FeedSourceInfo.t>, bool, viewContext) => state
let \"FeedFeedbackProvider": React.component<React.Context.props<state>>
let useFeedFeedbackContext: unit => state
let repostVia: unknown => option<via>
let \"FeedItemProvider": React.component<React.Context.props<Nullable.t<feedItem>>>
let useFeedItemFeedback: unit => itemFeedback
let useVideoWatchBinding: unit => VideoFeedFeedback.binding
