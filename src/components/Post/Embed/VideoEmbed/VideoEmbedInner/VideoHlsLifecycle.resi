type props = {
  playlist: string,
  setHasSubtitleTrack: bool => unit,
  setError: JsError.t => unit,
  videoRef: React.ref<Nullable.t<Bindings.BrowserVideo.element>>,
  setHlsLoading: bool => unit,
}

type result = {
  hlsRef: React.ref<Nullable.t<Bindings.Hls.instance>>,
  loop: bool,
  updateCuePositions: option<bool> => unit,
}

let useHLS: props => result
