type context = {events: EventEmitter3.t, register: unit => unit, unregister: unit => unit}
type props = {children: React.element, style?: NativeStyle.t}

let context = React.createContext({
  events: EventEmitter3.make(),
  register: () => (),
  unregister: () => (),
})

ReactState.setContextDisplayName(context, "GlobalGestureEventsContext")

module Provider = {
  let make = React.Context.provider(context)
}

@react.componentWithProps
let make = ({children, ?style}: props) => {
  let refCount = React.useRef(0)
  let events = React.useMemo0(() => EventEmitter3.make())
  let (enabled, setEnabled) = ReactState.useBoolState(false)
  let ctx = React.useMemo2(() => {
    events,
    register: () => {
      refCount.current = refCount.current + 1
      if refCount.current === 1 {
        setEnabled(true)
      }
    },
    unregister: () => {
      refCount.current = refCount.current - 1
      if refCount.current === 0 {
        setEnabled(false)
      }
    },
  }, (events, setEnabled))
  let gesture = GestureHandler.useGlobalPan({
    runOnJS: true,
    enabled,
    onBegin: event => events->EventEmitter3.emit("begin", event)->ignore,
    onUpdate: event => events->EventEmitter3.emit("update", event)->ignore,
    onDeactivate: event => events->EventEmitter3.emit("end", event)->ignore,
    onFinalize: event => events->EventEmitter3.emit("finalize", event)->ignore,
  })
  <Provider value=ctx>
    <GestureHandler.Detector gesture>
      <NativeView.Collapsable collapsable=false ?style>{children}</NativeView.Collapsable>
    </GestureHandler.Detector>
  </Provider>
}

let \"GlobalGestureEventsProvider" = make
let useGlobalGestureEvents = () => React.useContext(context)
