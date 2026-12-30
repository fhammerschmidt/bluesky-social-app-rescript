module ActionView: {
  let make: React.component<ToastTypes.actionProps>
}

let \"Action": React.component<ToastTypes.actionProps>

module IconView: {
  let make: React.component<ToastTypes.iconProps>
}

let \"Icon": React.component<ToastTypes.iconProps>

module TextView: {
  let make: React.component<ToastTypes.children>
}

let \"Text": React.component<ToastTypes.children>

module ConfigView: {
  let make: React.component<ToastTypes.configProps>
}

let \"ToastConfigProvider": React.component<ToastTypes.configProps>

module OuterView: {
  let make: React.component<ToastTypes.children>
}

let \"Outer": React.component<ToastTypes.children>

module Outlet: {
  let make: React.component<ToastTypes.outletProps>
}

let \"ToastOutlet": React.component<ToastTypes.outletProps>
let \"DURATION": float
let api: Sonner.api
let show: (React.element, option<ToastTypes.options>) => unit
let showText: (string, ToastTypes.options) => unit
