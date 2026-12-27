let stateContext = React.createContext(0.)
ReactState.setContextDisplayName(stateContext, "TickEveryMinuteContext")

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (tick, setTick) = ReactState.useFloatState(Date.now())
  React.useEffect0(() => {
    let timer = Timer.setInterval(() => setTick(Date.now()), 60_000.)
    Some(() => Timer.clearInterval(timer))
  })
  <StateProvider value=tick>{children->Option.getOr(React.null)}</StateProvider>
}

let \"Provider" = make

// Disabled callers must not subscribe. React 19's use() supports this
// conditional read without violating hook ordering.
let useTickEveryMinute = (~enabled=true, ()) =>
  enabled ? ReactState.useContextConditionally(stateContext) : 0.
