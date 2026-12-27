module Provider = {
  type props = {children: React.element}

  @module("@bsky.app/expo-scroll-edge-effect")
  external make: React.component<props> = "ScrollEdgeEffectProvider"
}

type props = {
  edge: [#top],
  effect: [#soft | #hidden],
  pointerEvents: [#none],
  style: NativeStyle.t,
}

@module("@bsky.app/expo-scroll-edge-effect")
external make: React.component<props> = "ScrollEdgeEffect"

@module("@bsky.app/expo-scroll-edge-effect")
external useScrollEdgeEffectRef: unit => ReactRef.t<Reanimated.scrollView> =
  "useScrollEdgeEffectRef"

module Header = {
  type props = {
    edge: [#top],
    style: NativeStyle.t,
    onLayout: NativeEvents.sizeEvent => unit,
    children: React.element,
  }

  @module("@bsky.app/expo-scroll-edge-effect")
  external make: React.component<props> = "ScrollEdgeEffect"
}
