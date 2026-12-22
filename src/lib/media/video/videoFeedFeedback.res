module Analytics = VideoAnalytics
module JsValue = Bindings.JsValue
module JsObject = Bindings.JsObject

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
let undef = JsValue.toUnknown(Nullable.undefined)
let nullValue = JsValue.toUnknown(Nullable.null)

let isVideoWatchInteraction = (interaction: looseInteraction) =>
  interaction.event === JsValue.toUnknown("app.bsky.feed.defs#interactionUnspecced") &&
  typeof(interaction.payload) == #object &&
  interaction.payload !== nullValue &&
  JsObject.get(interaction.payload, "type") === JsValue.toUnknown("videoWatch")

// Unknown, zero and nonfinite durations are not included.
let toVideoDurationMs = seconds =>
  switch seconds {
  | Some(seconds) if Bindings.JsValue.isFiniteNumber(seconds) && seconds > 0.0 =>
    let ms = Math.round(seconds *. 1000.0)
    ms > 0.0 ? Some(ms) : None
  | _ => None
  }

type interactionOptions = {
  attribution: attribution,
  segment: Analytics.segment,
  mode: mode,
  context: context,
  videoDurationSeconds?: float,
}

let buildVideoWatchInteraction = (options: interactionOptions): interaction => {
  let {attribution, segment, mode, context, ?videoDurationSeconds} = options
  let payload: payload = {
    kind: #videoWatch,
    durationMs: segment.durationMs,
    playbackSessionId: segment.playbackSessionId,
    segmentIndex: segment.segmentIndex,
    loop: segment.loop,
    muted: mode.muted,
    fullscreen: mode.fullscreen,
    autoplay: mode.autoplay,
    context,
    endReason: segment.endReason,
  }
  switch toVideoDurationMs(videoDurationSeconds) {
  | Some(ms) => payload.videoDurationMs = Some(ms)
  | None => ()
  }
  {
    item: attribution.item,
    event: #"app.bsky.feed.defs#interactionUnspecced",
    feedContext: attribution.feedContext,
    reqId: attribution.reqId,
    payload,
  }
}

type sourceLoad = {videoSource: unknown, duration: float}

// Pooled native players load other sources; only use the matching source length.
let getSourceLoadDurationSeconds = (load: sourceLoad, playlist) => {
  let {videoSource, duration} = load
  let uri = if typeof(videoSource) == #string {
    videoSource
  } else if typeof(videoSource) == #object && videoSource !== nullValue {
    JsObject.get(videoSource, "uri")
  } else {
    undef
  }
  uri === JsValue.toUnknown(playlist) ? Some(duration) : None
}

let isFinalVideoWatchSegment = (interaction: interaction) => {
  let reason = interaction.payload.endReason
  reason === #backgrounded || reason === #unmounted
}

type mediaKey = {postUri?: string, playlist: string}

// JSON.stringify on the actual tuple preserves the undefined-to-null slot.
let getVideoMediaKey = (options: mediaKey) =>
  JsObject.stringify(JsValue.toUnknown((options.postUri, options.playlist)))

type binding = {
  attribution: Nullable.t<attribution>,
  sendVideoWatch: Nullable.t<interaction => unit>,
}

let item = binding =>
  switch binding.attribution {
  | Nullable.Value(a) => Nullable.make(a.item)
  | _ => Nullable.undefined
  }

let feedContext = binding =>
  switch binding.attribution {
  | Nullable.Value(a) => a.feedContext
  | _ => None
  }

let reqId = binding =>
  switch binding.attribution {
  | Nullable.Value(a) => a.reqId
  | _ => None
  }

let isSameBinding = (a, b) =>
  a.sendVideoWatch === b.sendVideoWatch &&
  item(a) === item(b) &&
  feedContext(a) === feedContext(b) &&
  reqId(a) === reqId(b)

type sendOptions = {
  binding: binding,
  segment: Analytics.segment,
  mode: mode,
  context: context,
  videoDurationSeconds?: float,
}

@send external sendWatch: (binding, interaction) => unit = "sendVideoWatch"

let sendVideoWatchSegment = (options: sendOptions) => {
  let {binding, segment, mode, context, ?videoDurationSeconds} = options
  if JsValue.isTruthy(binding.attribution) && JsValue.isTruthy(binding.sendVideoWatch) {
    switch binding.attribution {
    | Nullable.Value(attribution) =>
      binding->sendWatch(
        buildVideoWatchInteraction({attribution, segment, mode, context, ?videoDurationSeconds}),
      )
    | _ => ()
    }
  }
}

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

// A tracker session belongs to one attribution/sender. Rebinding flushes the
// old session before constructing a new tracker with the previous eligibility.
let createBoundPlaybackDurationTracker = (options: trackerOptions): boundTracker => {
  let {binding, mode: initialMode, onSegment, enabled, ?now} = options
  let active = ref(false)
  let playing = ref(false)
  let foreground = ref(true)
  let buffering = ref(false)
  let muted = ref(initialMode.muted)
  let fullscreen = ref(initialMode.fullscreen)
  let autoplay = ref(initialMode.autoplay)
  let pendingAutoplay = ref(None)
  let currentBinding = ref(binding)
  let create = () => {
    let sessionBinding = currentBinding.contents
    Analytics.createPlaybackDurationTracker({
      enabled,
      ?now,
      onSegment: segment =>
        onSegment(
          segment,
          sessionBinding,
          {muted: muted.contents, fullscreen: fullscreen.contents, autoplay: autoplay.contents},
        ),
      onHoldResolved: looped => {
        switch pendingAutoplay.contents {
        | Some(next) if !looped => autoplay := next
        | _ => ()
        }
        pendingAutoplay := None
      },
    })
  }
  let tracker = ref(create())
  {
    observeProgress: position => tracker.contents.observeProgress(position),
    setActive: value => {
      active := value
      tracker.contents.setActive(value)
    },
    setPlaying: value => {
      playing := value
      tracker.contents.setPlaying(value)
    },
    setForeground: value => {
      foreground := value
      tracker.contents.setForeground(value)
    },
    setBuffering: value => {
      buffering := value
      tracker.contents.setBuffering(value)
    },
    setMode: update => {
      switch update.muted {
      | Some(next) if next !== muted.contents =>
        tracker.contents.split(#muteChanged)
        muted := next
      | _ => ()
      }
      switch update.fullscreen {
      | Some(next) if next !== fullscreen.contents =>
        tracker.contents.split(#fullscreenChanged)
        fullscreen := next
      | _ => ()
      }
      switch update.autoplay {
      | Some(next) =>
        if tracker.contents.isHolding() {
          pendingAutoplay := Some(next)
        } else {
          autoplay := next
        }
      | None => ()
      }
    },
    flush: reason => tracker.contents.flush(reason),
    rebind: next => {
      if !isSameBinding(next, currentBinding.contents) {
        tracker.contents.flush(#deactivated)
        currentBinding := next
        tracker := create()
        tracker.contents.setForeground(foreground.contents)
        tracker.contents.setBuffering(buffering.contents)
        tracker.contents.setPlaying(playing.contents)
        tracker.contents.setActive(active.contents)
      }
    },
  }
}
