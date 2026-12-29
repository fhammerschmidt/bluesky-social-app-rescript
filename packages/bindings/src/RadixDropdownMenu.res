type outsideTarget = BrowserPointer.target
type originalEvent = {target: outsideTarget}
type outsideEvent = {detail: {originalEvent: originalEvent}}
@send external preventOutsideDefault: outsideEvent => unit = "preventDefault"

module Root = {
  type props = {
    @as("open") open_: option<bool>,
    onOpenChange: bool => unit,
    children: React.element,
  }

  @module("@radix-ui/react-dropdown-menu") external make: React.component<props> = "Root"
}

module Trigger = {
  type props = {asChild: bool, children: React.element}
  @module("@radix-ui/react-dropdown-menu") external make: React.component<props> = "Trigger"
}

module Portal = {
  type props = {children: React.element}
  @module("@radix-ui/react-dropdown-menu") external make: React.component<props> = "Portal"
}

module Content = {
  type props = {
    ref?: ReactRef.t<Dom.element>,
    sideOffset: float,
    collisionPadding: {left: float, right: float, bottom: float},
    loop?: bool,
    @as("aria-label") ariaLabel?: string,
    onCloseAutoFocus?: NativeWeb.focusEvent => unit,
    onPointerDownOutside?: outsideEvent => unit,
    className: string,
    children: React.element,
  }

  @module("@radix-ui/react-dropdown-menu") external make: React.component<props> = "Content"
}

module Item = {
  type props = {asChild: bool, children: React.element}
  @module("@radix-ui/react-dropdown-menu") external make: React.component<props> = "Item"
}

module Separator = {
  type props = {style: JsxDOMStyle.t}
  @module("@radix-ui/react-dropdown-menu") external make: React.component<props> = "Separator"
}
