type event
@send external stopPropagation: event => unit = "stopPropagation"

type rootProps = {
  children?: React.element,
  value?: string,
  onValueChange?: string => unit,
  disabled?: bool,
  defaultValue?: string,
  @as("open") open_?: bool,
  defaultOpen?: bool,
  onOpenChange?: bool => unit,
  name?: string,
  autoComplete?: string,
  required?: bool,
}

type triggerHost = {
  ref: ReactRef.t<NativeView.node>,
  id: string,
  @as("type") buttonType: [#button],
  disabled: bool,
  @as("data-disabled") dataDisabled?: bool,
  @as("data-state") dataState: string,
  @as("aria-controls") ariaControls?: string,
  @as("aria-haspopup") ariaHasPopup?: [#listbox],
  @as("aria-expanded") ariaExpanded?: bool,
  onClick: unit => unit,
  onPointerDown: unit => unit,
  onKeyDown: unit => unit,
}

module Root = {
  @module("@radix-ui/react-select") external make: React.component<rootProps> = "Root"
}

module Trigger = {
  type props = {
    asChild?: bool,
    onFocus?: unit => unit,
    onBlur?: unit => unit,
    onMouseEnter?: unit => unit,
    onMouseLeave?: unit => unit,
    style?: JsxDOMStyle.t,
    children: React.element,
  }

  @module("@radix-ui/react-select") external make: React.component<props> = "Trigger"
}

module Value = {
  type props = {placeholder?: string, children?: React.element}
  @module("@radix-ui/react-select") external make: React.component<props> = "Value"
}

module Icon = {
  type props = {children: React.element}
  @module("@radix-ui/react-select") external make: React.component<props> = "Icon"
}

module Portal = {
  type props = {children: React.element}
  @module("@radix-ui/react-select") external make: React.component<props> = "Portal"
}

module Content = {
  type props = {
    style: JsxDOMStyle.t,
    position: [#popper],
    align: [#center],
    sideOffset: float,
    className: string,
    onKeyDown: event => unit,
    children: React.element,
  }

  @module("@radix-ui/react-select") external make: React.component<props> = "Content"
}

type styledChildren = {style: JsxDOMStyle.t, children: React.element}

module ScrollUpButton = {
  @module("@radix-ui/react-select")
  external make: React.component<styledChildren> = "ScrollUpButton"
}

module ScrollDownButton = {
  @module("@radix-ui/react-select")
  external make: React.component<styledChildren> = "ScrollDownButton"
}

module Viewport = {
  @module("@radix-ui/react-select") external make: React.component<styledChildren> = "Viewport"
}

module Item = {
  type props = {
    ref?: ReactRef.t<Dom.element>,
    value: string,
    onMouseEnter: unit => unit,
    onMouseLeave: unit => unit,
    onFocus: unit => unit,
    onBlur: unit => unit,
    style: JsxDOMStyle.t,
    children: React.element,
  }

  @module("@radix-ui/react-select") external make: React.component<props> = "Item"
}

module ItemText = {
  type props = {asChild: bool, children: React.element}
  @module("@radix-ui/react-select") external make: React.component<props> = "ItemText"
}

module ItemIndicator = {
  @module("@radix-ui/react-select") external make: React.component<styledChildren> = "ItemIndicator"
}

module Separator = {
  type props = {style: JsxDOMStyle.t}
  @module("@radix-ui/react-select") external make: React.component<props> = "Separator"
}
