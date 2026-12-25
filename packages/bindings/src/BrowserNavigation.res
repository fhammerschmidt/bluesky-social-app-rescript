// The same native browser node is returned by RN Web's scroll handle.
type node = Dom.element
type scrollHandle
@send external getScrollableNode: scrollHandle => Nullable.t<node> = "getScrollableNode"
@val @scope("document") external activeElement: Nullable.t<node> = "activeElement"
@send external contains: (node, Nullable.t<node>) => bool = "contains"
@get external scrollLeft: node => float = "scrollLeft"
@get external scrollWidth: node => float = "scrollWidth"
@get external clientWidth: node => float = "clientWidth"
@get external tagName: node => string = "tagName"
@get external isContentEditable: node => bool = "isContentEditable"
@get external parentElement: node => Nullable.t<node> = "parentElement"
type getAttribute = string => Nullable.t<string>
@get @return(nullable) external getAttributeValue: node => option<getAttribute> = "getAttribute"

@val @scope("Reflect")
external applyAttribute: (getAttribute, node, array<string>) => Nullable.t<string> = "apply"

type keyboardEvent = {
  defaultPrevented: bool,
  metaKey: bool,
  ctrlKey: bool,
  altKey: bool,
  shiftKey: bool,
  key: string,
  target: unknown,
}

type wheelEvent = {shiftKey: bool, deltaX: float, deltaY: float}
@send external preventKeyDefault: keyboardEvent => unit = "preventDefault"

type passive = {passive: bool}

@val @scope("window")
external addWindowKeydown: (@as("keydown") _, keyboardEvent => unit) => unit = "addEventListener"

@val @scope("window")
external removeWindowKeydown: (@as("keydown") _, keyboardEvent => unit) => unit =
  "removeEventListener"

@send
external addKeydown: (node, @as("keydown") _, keyboardEvent => unit) => unit = "addEventListener"

@send
external removeKeydown: (node, @as("keydown") _, keyboardEvent => unit) => unit =
  "removeEventListener"

type simpleEvent = [#mousedown | #touchstart | #touchend | #touchcancel | #scroll]
@send external addSimpleListener: (node, simpleEvent, unit => unit) => unit = "addEventListener"

@send
external addPassiveSimpleListener: (node, simpleEvent, unit => unit, passive) => unit =
  "addEventListener"

@send
external removeSimpleListener: (node, simpleEvent, unit => unit) => unit = "removeEventListener"

@send
external addWheelListener: (node, @as("wheel") _, wheelEvent => unit, passive) => unit =
  "addEventListener"

@send
external removeWheelListener: (node, @as("wheel") _, wheelEvent => unit) => unit =
  "removeEventListener"
