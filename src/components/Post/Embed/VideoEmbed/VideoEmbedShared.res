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

let impression = (ax, post, presentation) =>
  PostUi.metricEvent(
    ax,
    MetricEvent.videoImpression,
    {postUri: ?uri(post), postAuthorDid: ?authorDid(post), context: #embed, presentation},
  )

let playbackStart = (ax, post, presentation, autoplay) =>
  PostUi.metricEvent(
    ax,
    MetricEvent.videoPlaybackStart,
    {postUri: ?uri(post), postAuthorDid: ?authorDid(post), context: #embed, presentation, autoplay},
  )

let failed = (ax, embed, errorClass, errorMessage) =>
  PostUi.metricEvent(
    ax,
    MetricEvent.videoPlaybackFailed,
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
      PostUi.metricEvent(
        ax,
        MetricEvent.videoPlaybackDuration,
        {
          playbackSessionId: segment.playbackSessionId,
          segmentIndex: segment.segmentIndex,
          durationMs: segment.durationMs,
          endReason: segment.endReason,
          loop: segment.loop,
          postUri: ?uri(post),
          postAuthorDid: ?authorDid(post),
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
