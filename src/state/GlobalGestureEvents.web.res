type context = {events: EventEmitter3.t, register: unit => unit, unregister: unit => unit}
type props = {children: React.element, style?: NativeStyle.t}

@react.componentWithProps
let make = (_: props) =>
  JsExn.throw(JsError.make("GlobalGestureEventsProvider is not supported on web."))

let \"GlobalGestureEventsProvider" = make

let useGlobalGestureEvents = () =>
  JsExn.throw(JsError.make("useGlobalGestureEvents is not supported on web."))
