// Floating UI uses the actual DOM nodes returned by React Native Web and
// React DOM. Its callbacks and styles retain their native identities.
type middleware
type spacing = {padding: float}

type sizeArgs = {
  availableWidth: float,
  availableHeight: float,
  elements: {floating: Dom.element},
}

type sizeOptions = {padding: float, apply: sizeArgs => unit}

@module("@floating-ui/react-dom") external offset: float => middleware = "offset"
@module("@floating-ui/react-dom") external flip: spacing => middleware = "flip"
@module("@floating-ui/react-dom") external shift: spacing => middleware = "shift"
@module("@floating-ui/react-dom") external size: sizeOptions => middleware = "size"

type mount = (Dom.element, Dom.element, unit => unit) => unit => unit
@module("@floating-ui/react-dom") external autoUpdate: mount = "autoUpdate"

type refs = {
  setReference: ReactRef.callback<Dom.element>,
  setFloating: ReactRef.callback<Dom.element>,
}

type options = {@as("open") open_: bool, middleware: array<middleware>, whileElementsMounted: mount}
type result = {refs: refs, floatingStyles: ReactDOM.Style.t, isPositioned: bool}

@module("@floating-ui/react-dom") external useFloating: options => result = "useFloating"

type cssStyle
@get external style: Dom.element => cssStyle = "style"
@set external setMaxWidth: (cssStyle, string) => unit = "maxWidth"
@set external setMaxHeight: (cssStyle, string) => unit = "maxHeight"
