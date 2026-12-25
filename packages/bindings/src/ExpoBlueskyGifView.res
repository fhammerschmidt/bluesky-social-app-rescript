// The same native record is passed to the web and native GifView implementations.
type source = {src: string, @as("type") format: string}
type state = {isPlaying: bool, isLoaded: bool}
type stateChangeEvent = {nativeEvent: state}
type handle
@send external toggleAsync: handle => promise<unit> = "toggleAsync"
@module("react") external usePlayerState: state => (state, state => unit) = "useState"

type props = {
  source: string,
  sources: option<array<source>>,
  placeholderSource: option<string>,
  style: NativeStyle.t,
  autoplay: bool,
  onPlayerStateChange: stateChangeEvent => unit,
  ref: React.ref<Nullable.t<handle>>,
  accessibilityHint: string,
  accessibilityLabel: string,
}

@module("@bsky.app/expo-bluesky-gif-view") external make: React.component<props> = "GifView"
