type handle = {togglePlayback: unit => unit}

type props = {
  ref: Bindings.ReactRef.t<handle>,
  embed: RescriptAtproto.VideoView.t,
  setStatus: Bindings.BlueskyVideo.status => unit,
  setIsLoading: bool => unit,
  setIsActive: bool => unit,
  onPlaybackStart: bool => unit,
  onPlaybackProgress: (float, option<float>) => unit,
  onPlaybackModeChange?: VideoFeedFeedback.partialMode => unit,
  onError?: string => unit,
}

let \"VideoEmbedInnerNative" = React.component((_props: props) =>
  JsError.throwWithMessage("VideoEmbedInnerNative may not be used on web.")
)

let make = \"VideoEmbedInnerNative"
