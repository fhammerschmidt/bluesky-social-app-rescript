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
  type props = {key?: string, mask?: string, children: React.element}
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
  type props = {key?: string, cx: float, cy: float, r: float, fill?: string}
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
  type props = {x?: string, y?: string, width: string, height: string, rx?: string, fill: string}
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

@unboxed type length = Number(float) | Text(string)

module GlyphRoot = {
  type props = {
    viewBox: string,
    width: Nullable.t<length>,
    height: Nullable.t<length>,
    style: Nullable.t<NativeStyle.t>,
    children: React.element,
  }

  @module("react-native-svg") external make: React.component<props> = "default"
}

module GradientCanvas = {
  type props = {width: float, height: float, style: NativeStyle.t, children: React.element}
  @module("react-native-svg") external make: React.component<props> = "default"
}

module Defs = {
  type props = {children: React.element}
  @module("react-native-svg") external make: React.component<props> = "Defs"
}

module LinearGradient = {
  type props = {
    id: string,
    x1: string,
    y1: string,
    x2: string,
    y2: string,
    gradientUnits?: [#userSpaceOnUse | #objectBoundingBox],
    gradientTransform?: string,
    children: React.element,
  }

  @module("react-native-svg") external make: React.component<props> = "LinearGradient"
}

module Stop = {
  type props = {offset?: length, stopColor: string, stopOpacity?: float}
  @module("react-native-svg") external make: React.component<props> = "Stop"
}

module NumericPath = {
  type props = {
    d: string,
    fill: string,
    stroke?: string,
    strokeWidth?: float,
    strokeLinecap?: string,
    strokeLinejoin?: string,
  }

  @module("react-native-svg") external make: React.component<props> = "Path"
}

module ColoredCircle = {
  type props = {cx: float, cy: float, r: float, fill: string}
  @module("react-native-svg") external make: React.component<props> = "Circle"
}

module RadialGradient = {
  type props = {id: string, cx: string, cy: string, r: string, children: React.element}
  @module("react-native-svg") external make: React.component<props> = "RadialGradient"
}

module Ellipse = {
  type props = {cx: float, cy: float, rx: float, ry: float, fill: string}
  @module("react-native-svg") external make: React.component<props> = "Ellipse"
}

module ViewBoxFillRoot = {
  type props = {width: float, height: float, viewBox: string, fill: string, children: React.element}
  @module("react-native-svg") external make: React.component<props> = "default"
}

// Native SVG mask and image geometry used by overlapping avatar facepiles.
module Mask = {
  type props = {
    key?: string,
    id: string,
    maskUnits: [#userSpaceOnUse | #objectBoundingBox],
    x: float,
    y: float,
    width: float,
    height: float,
    children: React.element,
  }

  @module("react-native-svg") external make: React.component<props> = "Mask"
}

module Image = {
  type props = {
    href?: string,
    x: float,
    y: float,
    width: float,
    height: float,
    preserveAspectRatio: string,
  }

  @module("react-native-svg") external make: React.component<props> = "Image"
}

module StyledRoot = {
  type props = {
    fill: string,
    viewBox: string,
    style: NativeStyle.t,
    ref?: ReactRef.t<instance>,
    children: React.element,
  }

  @module("react-native-svg") external make: React.component<props> = "default"
}

// Outline icons share the SVG package's string-or-number geometry and
// optional native styles without translating the original path data.
module OutlineRoot = {
  type props = {
    viewBox: string,
    fill: string,
    stroke: string,
    strokeWidth: float,
    strokeLinecap?: string,
    width: option<length>,
    height: option<length>,
    style: option<NativeStyle.t>,
    children: React.element,
  }

  @module("react-native-svg") external make: React.component<props> = "default"
}

module OutlineRect = {
  type props = {x: string, y: string, width: string, height: string, strokeLinejoin: string}
  @module("react-native-svg") external make: React.component<props> = "Rect"
}

module OutlineEllipse = {
  type props = {cx: string, cy: string, rx: string, ry: string}
  @module("react-native-svg") external make: React.component<props> = "Ellipse"
}

module OutlineLine = {
  type props = {x1: string, y1: string, x2: string, y2: string, strokeLinecap: string}
  @module("react-native-svg") external make: React.component<props> = "Line"
}

// Animated stroke props accepted by the native SVG component factories.
type dashOffset = {strokeDashoffset: float}

module AnimatedStrokeCircle = {
  type props = {
    animatedProps: dashOffset,
    cx: string,
    cy: string,
    r: string,
    fill: string,
    stroke: unknown,
    strokeWidth: float,
    strokeDasharray: float,
  }

  @module("react-native-svg") external source: React.component<props> = "Circle"
}

module AnimatedStrokePath = {
  type props = {
    animatedProps: dashOffset,
    stroke: unknown,
    d: string,
    strokeWidth: float,
    strokeDasharray: float,
  }

  @module("react-native-svg") external source: React.component<props> = "Path"
}

// Native SVG paint may be a platform color value, not just a string.
module PaintPath = {
  type props = {d: string, fill: unknown}
  @module("react-native-svg") external make: React.component<props> = "Path"
}

module StringStop = {
  type props = {offset: string, stopColor: string, stopOpacity: string}
  @module("react-native-svg") external make: React.component<props> = "Stop"
}

module FilledPaintPath = {
  type props = {fill: unknown, fillRule: [#evenodd], clipRule: [#evenodd], d: string}
  @module("react-native-svg") external make: React.component<props> = "Path"
}
