type source = {src: string, @as("type") format: string}
type stateChangeEvent = {nativeEvent: {isPlaying: bool, isLoaded: bool}}

type handle = {
  playAsync: unit => promise<unit>,
  pauseAsync: unit => promise<unit>,
  toggleAsync: unit => promise<unit>,
}

type props = {
  autoplay?: bool,
  source?: string,
  sources?: array<source>,
  placeholderSource?: string,
  style?: Bindings.NativeStyle.t,
  onPlayerStateChange?: stateChangeEvent => unit,
  ref?: Bindings.ReactRef.t<handle>,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  testID?: string,
  children?: React.element,
}

type staticDescriptor = {
  value: array<string> => promise<unit>,
  enumerable: bool,
  writable: bool,
  configurable: bool,
}

@val @scope("Object")
external definePrefetch: (
  React.component<props>,
  @as("prefetchAsync") _,
  staticDescriptor,
) => React.component<props> = "defineProperty"

let withPrefetch = (component, prefetch) =>
  definePrefetch(
    component,
    {value: prefetch, enumerable: false, writable: true, configurable: true},
  )
