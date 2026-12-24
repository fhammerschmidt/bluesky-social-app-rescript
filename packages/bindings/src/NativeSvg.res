// SVG root props are open: callers forward accessibility, event and other
// native props, in addition to the known dimensions, style and children.
type props = dict<unknown>
type instance
@module("react-native-svg") external svg: React.component<props> = "default"
@module("react-native-svg") external path: React.component<props> = "Path"
@module("react-native-svg") external circle: React.component<props> = "Circle"
@module("react-native-svg") external rect: React.component<props> = "Rect"

module Root = {
  type props = {
    style: NativeStyle.t,
    width: float,
    height: float,
    pointerEvents: [#none],
    children: React.element,
  }

  @module("react-native-svg") external make: React.component<props> = "default"
}

module FilledPath = {
  type props = {d: string, fill: string, fillRule: [#evenodd]}
  @module("react-native-svg") external make: React.component<props> = "Path"
}

module Group = {
  type props = {key?: string, children: React.element}
  @module("react-native-svg") external make: React.component<props> = "G"
}

module Rect = {
  type props = {
    x: float,
    y: float,
    width: float,
    height: float,
    rx: float,
    fill: string,
    stroke?: string,
    strokeWidth?: float,
  }

  @module("react-native-svg") external make: React.component<props> = "Rect"
}

module Circle = {
  type props = {key?: string, cx: float, cy: float, r: float}
  @module("react-native-svg") external make: React.component<props> = "Circle"
}
