type event
@get external eventType: event => string = "type"
@send external preventDefault: event => unit = "preventDefault"

module Root = {
  type props = {
    @as("open") open_: bool,
    onOpenChange: bool => unit,
    modal: bool,
    children: React.element,
  }

  @module("@radix-ui/react-popover") external make: React.component<props> = "Root"
}

module Trigger = {
  type props = {asChild: bool, children: React.element}
  @module("@radix-ui/react-popover") external make: React.component<props> = "Trigger"
}

module Portal = {
  type props = {children: React.element}
  @module("@radix-ui/react-popover") external make: React.component<props> = "Portal"
}

module Content = {
  type props = {
    className: string,
    @as("aria-label") ariaLabel: string,
    side: [#top | #bottom],
    sideOffset: float,
    collisionPadding: float,
    onInteractOutside: event => unit,
    style: JsxDOMStyle.t,
    children: React.element,
  }

  @module("@radix-ui/react-popover") external make: React.component<props> = "Content"
}

module Arrow = {
  type props = {width: float, height: float, fill: string}
  @module("@radix-ui/react-popover") external make: React.component<props> = "Arrow"
}
