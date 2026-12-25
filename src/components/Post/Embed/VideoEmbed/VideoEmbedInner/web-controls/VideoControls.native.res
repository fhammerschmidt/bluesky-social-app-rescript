type props = {
  videoRef: React.ref<Nullable.t<Bindings.BrowserVideo.element>>,
  hlsRef: React.ref<Nullable.t<Bindings.Hls.instance>>,
  active: bool,
  setActive: unit => unit,
  focused: bool,
  setFocused: bool => unit,
  onScreen: bool,
  fullscreenRef: React.ref<Nullable.t<Bindings.BrowserNavigation.node>>,
  hlsLoading: bool,
  hasSubtitleTrack: bool,
  isGif: bool,
  altText?: string,
  updateCuePositions: option<bool> => unit,
}

let \"Controls" = React.component((_props: props) =>
  JsError.throwWithMessage("VideoWebControls may not be used on native.")
)

let make = \"Controls"
