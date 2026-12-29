type glyphLayer = (float, string)
type glyphEntry = (float, array<glyphLayer>)

type glyphMap = {
  m: {
    f: string,
    u: float,
    z: float,
    s: float,
    h?: string,
    l?: string,
    w?: bool,
  },
  i: dict<glyphEntry>,
}

// React Native ColorValue accepts native opaque colors as well as strings.
type props = {
  name: string,
  size: float,
  color: unknown,
  style: NativeStyle.t,
  testID: option<string>,
  allowFontScaling: bool,
}

@module("react-native-nano-icons")
external createIconSet: glyphMap => React.component<props> = "createNanoIconSet"

type fontIntegrityIssue = {
  family: string,
  fontFamily: string,
  linking: [#static | #dynamic],
  message: string,
  cause?: unknown,
}

@module("react-native-nano-icons")
external addFontIntegrityListener: (
  (fontIntegrityIssue, [#found | #resolved]) => unit
) => unit => unit = "addFontIntegrityListener"
