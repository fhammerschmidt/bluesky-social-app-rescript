type context = {events: EventEmitter3.t, register: unit => unit, unregister: unit => unit}
type props = {children: React.element, style?: NativeStyle.t}
let make: React.component<props>
let \"GlobalGestureEventsProvider": React.component<props>
let useGlobalGestureEvents: unit => context
