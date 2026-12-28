@module("@radix-ui/react-focus-guards") external useFocusGuards: unit => unit = "useFocusGuards"

module Scope = {
  type props = {loop: bool, trapped: bool, asChild: bool, children: React.element}
  @module("@radix-ui/react-focus-scope") external make: React.component<props> = "FocusScope"
}

module RemoveScrollBar = {
  type props = {}
  @module("react-remove-scroll-bar") external make: React.component<props> = "RemoveScrollBar"
}

module DismissableLayer = {
  type outsideEvent
  @send external preventDefault: outsideEvent => unit = "preventDefault"

  type props = {
    role?: [#dialog],
    @as("aria-modal") ariaModal?: bool,
    onInteractOutside: outsideEvent => unit,
    onFocusOutside: outsideEvent => unit,
    onDismiss: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("@radix-ui/react-dismissable-layer")
  external make: React.component<props> = "DismissableLayer"
}
