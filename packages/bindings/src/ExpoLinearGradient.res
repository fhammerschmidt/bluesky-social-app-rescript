type point = {x: float, y: float}

type props = {
  colors: array<string>,
  start?: point,
  end?: point,
  style: NativeStyle.t,
  children: React.element,
}

@module("expo-linear-gradient") external make: React.component<props> = "LinearGradient"

module Background = {
  type props = {
    testID?: string,
    colors: array<string>,
    locations: array<float>,
    start?: point,
    end?: point,
    style: NativeStyle.t,
  }

  @module("expo-linear-gradient") external make: React.component<props> = "LinearGradient"
}

module Swatch = {
  type props = {colors: array<string>, start: point, end: point, style: NativeStyle.t}
  @module("expo-linear-gradient") external make: React.component<props> = "LinearGradient"
}

module Simple = {
  type props = {colors: array<string>, style: NativeStyle.t}
  @module("expo-linear-gradient") external make: React.component<props> = "LinearGradient"
}

// Expo accepts the native coordinate tuples as well as object points.
module TupleBackground = {
  type point = (float, float)

  type props = {
    key?: string,
    pointerEvents?: [#none],
    style: NativeStyle.t,
    start: point,
    end: point,
    colors: array<string>,
    locations?: array<float>,
  }

  @module("expo-linear-gradient") external make: React.component<props> = "LinearGradient"
}

module TupleContent = {
  type props = {
    colors: array<string>,
    style: NativeStyle.t,
    start: option<(float, float)>,
    end: option<(float, float)>,
    children: option<React.element>,
  }

  @module("expo-linear-gradient") external make: React.component<props> = "LinearGradient"
}
