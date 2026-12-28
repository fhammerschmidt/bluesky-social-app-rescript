// Native DOM pointer geometry retains fractional coordinates and exact event references.
type rect = {left: float, top: float, right: float}
@get external offsetWidth: Dom.element => float = "offsetWidth"
@get external offsetHeight: Dom.element => float = "offsetHeight"
@send external rect: Dom.element => rect = "getBoundingClientRect"
@get external currentTarget: ReactEvent.Pointer.t => Dom.element = "currentTarget"
@get external clientX: ReactEvent.Pointer.t => float = "clientX"
@get external clientY: ReactEvent.Pointer.t => float = "clientY"
@get external pointerId: ReactEvent.Pointer.t => float = "pointerId"
type pointerEvent = {pointerId: float, clientX: float, clientY: float}
@send external preventDefault: pointerEvent => unit = "preventDefault"
type pointerType = [#pointermove | #pointerup | #pointercancel]

@val @scope("window")
external addListener: (pointerType, pointerEvent => unit) => unit = "addEventListener"

@val @scope("window")
external removeListener: (pointerType, pointerEvent => unit) => unit = "removeEventListener"

type resizeObserver
@new external resizeObserver: (unit => unit) => resizeObserver = "ResizeObserver"
@send external observe: (resizeObserver, Dom.element) => unit = "observe"
@send external disconnect: resizeObserver => unit = "disconnect"

@instanceOf("Element") type element = private Dom.element
@unboxed type target = Element(element) | Other(dict<unknown>)
@get external target: ReactEvent.Pointer.t => target = "target"
@send external setPointerCapture: (element, float) => unit = "setPointerCapture"
@send external releasePointerCapture: (element, float) => unit = "releasePointerCapture"
type horizontalRect = {left: float, width: float}
@send external horizontalRect: Dom.element => horizontalRect = "getBoundingClientRect"

// Native pointer capture uses the original event target, including method receiver.
@get external directTarget: ReactEvent.Pointer.t => element = "target"

type resizeBox = {blockSize: float, inlineSize: float}
type resizeEntry = {target: Dom.element}

@get @return(nullable)
external borderBoxSize: resizeEntry => option<array<resizeBox>> = "borderBoxSize"

@new
external resizeObserverEntries: (array<resizeEntry> => unit) => resizeObserver = "ResizeObserver"

@send external unobserve: (resizeObserver, Dom.element) => unit = "unobserve"

@get external contentRect: resizeEntry => NativeEvents.size = "contentRect"
