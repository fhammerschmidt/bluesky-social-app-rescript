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

let \"VideoEmbedInnerNative": React.component<props>
let make: React.component<props>
