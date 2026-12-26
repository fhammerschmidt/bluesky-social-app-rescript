type props = {embed: RescriptAtproto.VideoView.t, post?: RescriptAtproto.PostView.t}
@get @return(nullable) external postValue: props => option<RescriptAtproto.PostView.t> = "post"

type appState = [#active | #background | #inactive | #unknown | #extension]
@module("#/lib/appState") external getCurrentState: unit => appState = "getCurrentState"

@module("#/lib/appState")
external useOnAppStateChange: (appState => unit) => unit = "useOnAppStateChange"

@module("#/features/feedFeedback/FeedFeedback")
external useVideoWatchBinding: unit => VideoFeedFeedback.binding = "useVideoWatchBinding"

let isGif = embed => embed->RescriptAtproto.VideoView.presentation === Some("gif")
let presentation = embed => isGif(embed) ? #gif : #video
let uri = post => post->Option.map(RescriptAtproto.PostView.uri)
let authorDid = post => post->Option.map(post => post->RescriptAtproto.PostView.authorDid)

let aspectRatio = embed => {
  switch embed->RescriptAtproto.VideoView.aspectRatioOrAbsent {
  | Some(dims) =>
    let ratio = dims.width / dims.height
    Float.isNaN(ratio) ? None : Some(ratio)
  | None => None
  }
}

let constrainedAspect = aspect =>
  aspect->Option.map(ratio => Math.max(ratio, 0.5))->Option.getOr(1.0)

let mediaKey = (props: props) =>
  VideoFeedFeedback.getVideoMediaKey({
    postUri: ?{props->postValue->uri},
    playlist: props.embed->RescriptAtproto.VideoView.playlist,
  })

type durationAttrs = {
  ...VideoAnalytics.segment,
  postUri: option<string>,
  postAuthorDid: option<string>,
  context: VideoFeedFeedback.context,
  presentation: PlaybackTelemetry.presentation,
}

type impressionAttrs = {
  postUri: option<string>,
  postAuthorDid: option<string>,
  context: VideoFeedFeedback.context,
  presentation: PlaybackTelemetry.presentation,
}

type startAttrs = {...impressionAttrs, autoplay: bool}

type failureAttrs = {
  surface: PlaybackTelemetry.surface,
  presentation: PlaybackTelemetry.presentation,
  errorClass: string,
  errorMessage: string,
  playlist: string,
}

@send
external durationMetric: (
  PostUi.analytics,
  @as("video:playback:duration") _,
  durationAttrs,
) => unit = "metric"

@send
external impressionMetric: (PostUi.analytics, @as("video:impression") _, impressionAttrs) => unit =
  "metric"

@send
external startMetric: (PostUi.analytics, @as("video:playback:start") _, startAttrs) => unit =
  "metric"

@send
external failureMetric: (PostUi.analytics, @as("video:playback:failed") _, failureAttrs) => unit =
  "metric"

let impression = (ax, post, presentation) =>
  impressionMetric(
    ax,
    {postUri: uri(post), postAuthorDid: authorDid(post), context: #embed, presentation},
  )

let playbackStart = (ax, post, presentation, autoplay) =>
  startMetric(
    ax,
    {postUri: uri(post), postAuthorDid: authorDid(post), context: #embed, presentation, autoplay},
  )

let failed = (ax, embed, errorClass, errorMessage) =>
  failureMetric(
    ax,
    {
      surface: #feed,
      presentation: presentation(embed),
      errorClass,
      errorMessage: errorMessage->String.slice(~start=0, ~end=256),
      playlist: embed->RescriptAtproto.VideoView.playlist,
    },
  )

let createTracker = (
  ax,
  post,
  embed,
  binding,
  duration: React.ref<option<float>>,
  segmentPresentation: unit => PlaybackTelemetry.presentation,
) => {
  let tracker = VideoFeedFeedback.createBoundPlaybackDurationTracker({
    enabled: !isGif(embed),
    binding,
    mode: {muted: true, fullscreen: false, autoplay: true},
    onSegment: (segment, binding, mode) => {
      durationMetric(
        ax,
        {
          playbackSessionId: segment.playbackSessionId,
          segmentIndex: segment.segmentIndex,
          durationMs: segment.durationMs,
          endReason: segment.endReason,
          loop: segment.loop,
          postUri: uri(post),
          postAuthorDid: authorDid(post),
          context: #embed,
          presentation: segmentPresentation(),
        },
      )
      VideoFeedFeedback.sendVideoWatchSegment({
        binding,
        segment,
        mode,
        context: #embed,
        videoDurationSeconds: ?duration.current,
      })
    },
  })
  tracker.setForeground(getCurrentState() == #active)
  tracker
}

module ErrorBoundary = {
  type props = {
    renderError: unknown => React.element,
    getErrorMetadata?: JsError.t => VideoWebErrors.metadata,
    children: React.element,
  }

  @module("#/view/com/util/ErrorBoundary") external make: React.component<props> = "ErrorBoundary"
}

module FallbackContainer = {
  let make = VideoFallback.\"Container"
}

module FallbackText = {
  let make = VideoFallback.\"Text"
}

module FallbackRetry = {
  let make = VideoFallback.\"RetryButton"
}
