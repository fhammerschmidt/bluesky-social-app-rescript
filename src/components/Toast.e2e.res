let \"DURATION" = 0.0

module ActionView = {
  @react.componentWithProps
  let make = (_: ToastTypes.actionProps) => React.null
}

let \"Action" = ActionView.make

module IconView = {
  @react.componentWithProps
  let make = (_: ToastTypes.iconProps) => React.null
}

let \"Icon" = IconView.make

module TextView = {
  @react.componentWithProps
  let make = (_: ToastTypes.children) => React.null
}

let \"Text" = TextView.make

module ConfigView = {
  @react.componentWithProps
  let make = (_: ToastTypes.configProps) => React.null
}

let \"ToastConfigProvider" = ConfigView.make

module OuterView = {
  @react.componentWithProps
  let make = (_: ToastTypes.children) => React.null
}

let \"Outer" = OuterView.make

module Outlet = {
  @react.componentWithProps
  let make = (_: ToastTypes.outletProps) => React.null
}

let \"ToastOutlet" = Outlet.make

type noops = {
  success: unit => unit,
  wiggle: unit => unit,
  error: unit => unit,
  warning: unit => unit,
  info: unit => unit,
  promise: unit => unit,
  custom: unit => unit,
  loading: unit => unit,
  dismiss: unit => unit,
}

@val @scope("Object")
external noopApi: (unit => unit, noops) => Sonner.api = "assign"

let api = noopApi(
  () => (),
  {
    success: () => (),
    wiggle: () => (),
    error: () => (),
    warning: () => (),
    info: () => (),
    promise: () => (),
    custom: () => (),
    loading: () => (),
    dismiss: () => (),
  },
)

let show = (_, _) => ()
let showText = (_, _) => ()
