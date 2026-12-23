// Preserve React's native state/setter behavior for the generic input.
@module("react") external useState: 'a => ('a, 'a => unit) = "useState"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

type timer
@val external setInterval: (unit => unit, float) => timer = "setInterval"
@val external clearInterval: timer => unit = "clearInterval"

let useThrottledValue = (value, time) => {
  let pendingValueRef = React.useRef(value)
  let (throttledValue, setThrottledValue) = useState(value)
  React.useEffect1(() => {
    pendingValueRef.current = value
    None
  }, [value])
  let handleTick = useNonReactiveCallback(() => {
    if pendingValueRef.current !== throttledValue {
      setThrottledValue(pendingValueRef.current)
    }
  })
  React.useEffect2(() => {
    let id = setInterval(handleTick, time)
    Some(() => clearInterval(id))
  }, (handleTick, time))
  throttledValue
}
