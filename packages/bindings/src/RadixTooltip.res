module Provider = {
  type props = {delayDuration: float, children: React.element}
  @module("@radix-ui/react-tooltip") external make: React.component<props> = "Provider"
}

module Root = {
  type props = {children: React.element}
  @module("@radix-ui/react-tooltip") external make: React.component<props> = "Root"
}

module Trigger = {
  type props = {asChild: bool, children: React.element}
  @module("@radix-ui/react-tooltip") external make: React.component<props> = "Trigger"
}

module Portal = {
  type props = {children: React.element}
  @module("@radix-ui/react-tooltip") external make: React.component<props> = "Portal"
}

module Content = {
  type props = {
    side: [#top],
    sideOffset: float,
    collisionPadding: float,
    style: JsxDOMStyle.t,
    children: React.element,
  }

  @module("@radix-ui/react-tooltip") external make: React.component<props> = "Content"
}

module Arrow = {
  type props = {width: float, height: float, fill: string}
  @module("@radix-ui/react-tooltip") external make: React.component<props> = "Arrow"
}
