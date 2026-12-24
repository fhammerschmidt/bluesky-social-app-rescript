type intensity = {intensity: float}

type props = {
  pointerEvents: [#none],
  style: NativeStyle.t,
  tint: [#dark],
  animatedProps: intensity,
}

@module("expo-blur") external make: React.component<props> = "BlurView"
