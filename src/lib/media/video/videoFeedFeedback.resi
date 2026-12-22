module Analytics = VideoAnalytics

type context = [#embed | #immersiveFeed]

type attribution = {
  item: RescriptAtproto.Identifiers.uriString,
  feedContext?: string,
  reqId?: string,
}

type mode = {muted: bool, fullscreen: bool, autoplay: bool}

type payload = {
  @as("type") kind: [#videoWatch],
  durationMs: float,
  playbackSessionId: string,
  segmentIndex: float,
  loop: float,
  muted: bool,
  fullscreen: bool,
  autoplay: bool,
  context: context,
  endReason: Analytics.endReason,
  mutable videoDurationMs?: float,
}

type interaction = {
  item: RescriptAtproto.Identifiers.uriString,
  event: [#"app.bsky.feed.defs#interactionUnspecced"],
  feedContext: option<string>,
  reqId: option<string>,
  payload: payload,
}

type looseInteraction = {event: unknown, payload: unknown}
let isVideoWatchInteraction: looseInteraction => bool
let toVideoDurationMs: option<float> => option<float>

type interactionOptions = {
  attribution: attribution,
  segment: Analytics.segment,
  mode: mode,
  context: context,
  videoDurationSeconds?: float,
}

let buildVideoWatchInteraction: interactionOptions => interaction
type sourceLoad = {videoSource: unknown, duration: float}
let getSourceLoadDurationSeconds: (sourceLoad, string) => option<float>
let isFinalVideoWatchSegment: interaction => bool
type mediaKey = {postUri?: string, playlist: string}
let getVideoMediaKey: mediaKey => string

type binding = {
  attribution: Nullable.t<attribution>,
  sendVideoWatch: Nullable.t<interaction => unit>,
}

type sendOptions = {
  binding: binding,
  segment: Analytics.segment,
  mode: mode,
  context: context,
  videoDurationSeconds?: float,
}

let sendVideoWatchSegment: sendOptions => unit

type trackerOptions = {
  binding: binding,
  mode: mode,
  onSegment: (Analytics.segment, binding, mode) => unit,
  enabled: bool,
  now?: unit => float,
}

type partialMode = {muted?: bool, fullscreen?: bool, autoplay?: bool}

type boundTracker = {
  observeProgress: float => unit,
  setActive: bool => unit,
  setPlaying: bool => unit,
  setForeground: bool => unit,
  setBuffering: bool => unit,
  setMode: partialMode => unit,
  flush: Analytics.endReason => unit,
  rebind: binding => unit,
}

let createBoundPlaybackDurationTracker: trackerOptions => boundTracker
