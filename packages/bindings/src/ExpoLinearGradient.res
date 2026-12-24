type point = {x: float, y: float}

type props = {
  colors: array<string>,
  start: point,
  end: point,
  style: NativeStyle.t,
  children: React.element,
}

@module("expo-linear-gradient") external make: React.component<props> = "LinearGradient"
