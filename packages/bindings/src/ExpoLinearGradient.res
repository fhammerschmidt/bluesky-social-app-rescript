type point = {x: float, y: float}

type props = {
  colors: array<string>,
  start: point,
  end: point,
  style: NativeStyle.t,
  children: React.element,
}

@module("expo-linear-gradient") external make: React.component<props> = "LinearGradient"

module Background = {
  type props = {
    colors: array<string>,
    locations: array<float>,
    start: point,
    end: point,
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
