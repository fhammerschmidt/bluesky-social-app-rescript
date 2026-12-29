type intensity = {intensity: float}

type props = {
  pointerEvents: [#none],
  style: NativeStyle.t,
  tint: [#dark],
  animatedProps: intensity,
}

@module("expo-blur") external make: React.component<props> = "BlurView"

module Content = {
  type props = {intensity: float, tint: [#dark], style: NativeStyle.t, children: React.element}
  @module("expo-blur") external make: React.component<props> = "BlurView"
}

module Static = {
  type props = {intensity: float, tint: [#dark], style: NativeStyle.t}
  @module("expo-blur") external make: React.component<props> = "BlurView"
}

module AnimatedContent = {
  type props = {
    animatedProps: intensity,
    style: NativeStyle.t,
    tint: [#systemMaterialDark],
    children: React.element,
  }

  @module("expo-blur") external make: React.component<props> = "BlurView"
}
