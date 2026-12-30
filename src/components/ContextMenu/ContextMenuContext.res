type measurement = NativeDimensions.rect
type mode = [#full | #"auxiliary-only"]
type point = {x: float, y: float}
type hoverableTarget = {id: string, rect: measurement}
type alignment = [#left | #right]

type state = {
  isOpen: bool,
  measurement: Null.t<measurement>,
  animationSV: Reanimated.sharedValue<float>,
  translationSV: Reanimated.sharedValue<float>,
  mode: mode,
  @as("open") open_: (measurement, mode) => unit,
  returnLocationSV: Reanimated.sharedValue<Null.t<point>>,
  close: unit => unit,
  registerHoverable: (string, measurement, unit => unit) => unit,
  hoverablesSV: Reanimated.sharedValue<dict<hoverableTarget>>,
  hoveredMenuItem: Null.t<string>,
  setHoveredMenuItem: Null.t<string> => unit,
  onTouchUpMenuItem: string => unit,
}

type menu = {align: alignment, xOffset: float}
type item = {disabled: bool, destructive: bool}

let context = React.createContext((Null.null: Null.t<state>))
ReactState.setContextDisplayName(context, "ContextMenuContext")
let menuContext = React.createContext((Null.null: Null.t<menu>))
ReactState.setContextDisplayName(menuContext, "ContextMenuMenuContext")
let itemContext = React.createContext((Null.null: Null.t<item>))
ReactState.setContextDisplayName(itemContext, "ContextMenuItemContext")

module Provider = {
  let make = React.Context.provider(context)
}

module MenuProvider = {
  let make = React.Context.provider(menuContext)
}

module ItemProvider = {
  let make = React.Context.provider(itemContext)
}

let useContextMenuContext = () =>
  switch React.useContext(context) {
  | Null.Value(value) => value
  | Null.Null =>
    JsExn.throw(JsError.make("useContextMenuContext must be used within a Context.Provider"))
  }

let useContextMenuMenuContext = () =>
  switch React.useContext(menuContext) {
  | Null.Value(value) => value
  | Null.Null =>
    JsExn.throw(JsError.make("useContextMenuMenuContext must be used within a Context.Provider"))
  }

let useContextMenuItemContext = () =>
  switch React.useContext(itemContext) {
  | Null.Value(value) => value
  | Null.Null =>
    JsExn.throw(JsError.make("useContextMenuItemContext must be used within a Context.Provider"))
  }

let \"Context" = context
let \"MenuContext" = menuContext
let \"ItemContext" = itemContext
