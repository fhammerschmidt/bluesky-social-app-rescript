let \"HLSUnsupportedError" = VideoWebErrors.unsupportedConstructor
let \"VideoNotFoundError" = VideoWebErrors.notFoundConstructor
let \"HLSFatalError" = VideoWebErrors.fatalConstructor

type playbackState = [#playing | #paused | #buffering]

type props = {
  embed: RescriptAtproto.VideoView.t,
  active: bool,
  setActive: unit => unit,
  onScreen: bool,
  lastKnownTime: React.ref<option<float>>,
  onPlaybackStart: bool => unit,
  onPlaybackProgress: (float, float) => unit,
  onPlaybackModeChange: VideoFeedFeedback.partialMode => unit,
  onPlaybackStateChange: playbackState => unit,
  onPlaybackEnd: unit => unit,
}

let \"VideoEmbedInnerWeb" = React.component((_props: props) =>
  JsError.throwWithMessage("VideoEmbedInnerWeb may not be used on native.")
)

let make = \"VideoEmbedInnerWeb"
