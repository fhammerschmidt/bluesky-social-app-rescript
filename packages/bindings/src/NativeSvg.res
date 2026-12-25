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

// SVG geometry accepts string lengths. Keep the original fixed icon geometry
// values and the optional style (including explicitly undefined) intact.
module IconRoot = {
  type props = {
    testID: string,
    width: float,
    height: float,
    viewBox: string,
    fill: string,
    stroke: string,
    style: option<NativeStyle.t>,
    children: React.element,
  }

  @module("react-native-svg") external make: React.component<props> = "default"
}

module StringCircle = {
  type props = {cx: string, cy: string, r: string, fill: string}
  @module("react-native-svg") external make: React.component<props> = "Circle"
}

module StringRect = {
  type props = {x?: string, y?: string, width: string, height: string, rx: string, fill: string}
  @module("react-native-svg") external make: React.component<props> = "Rect"
}

module StringPath = {
  type props = {
    d: string,
    fill?: string,
    stroke?: string,
    strokeWidth?: string,
    strokeLinecap?: string,
    strokeLinejoin?: string,
  }

  @module("react-native-svg") external make: React.component<props> = "Path"
}

module StringRoot = {
  type props = {width: string, height: string, children: React.element}
  @module("react-native-svg") external make: React.component<props> = "default"
}

module StringLine = {
  type props = {x1: string, y1: string, x2: string, y2: string, stroke: string, strokeWidth: string}
  @module("react-native-svg") external make: React.component<props> = "Line"
}
