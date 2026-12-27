type appReturn = {id: float, timestamp: float}
type anyAppReturn = {id: float, timestamp: float, timeAway: float, isSignificant: bool}
type subscription = {remove: unit => unit}

let getCurrentState = () => NativeApi.AppState.currentState

let onAppStateChange = callback => {
  let previous = ref(getCurrentState())
  NativeApi.AppState.addChangeListener(next => {
    if Nullable.make(next) !== previous.contents {
      previous := Nullable.make(next)
      callback(next)
    }
  })
}

let useOnAppStateChange = callback => React.useEffect1(() => {
    let sub = onAppStateChange(callback)
    Some(() => NativeApi.AppState.remove(sub))
  }, [callback])

let useAppState = () => {
  let (state, setState) = ReactState.useNullableVariantValueState(getCurrentState())
  useOnAppStateChange(setState)
  state
}

@module("#/env") external isIos: bool = "IS_IOS"
let returnMinTimeAway = isIos ? 30_000. : 60_000.
let \"RETURN_MIN_TIME_AWAY" = returnMinTimeAway
type listener<'a> = {notify: 'a => unit}
let returnListeners: Set.t<listener<appReturn>> = Set.make()
let anyReturnListeners: Set.t<listener<anyAppReturn>> = Set.make()
let trackingReturns = ref(false)
let lastReturnId = ref(0.)
let lastAnyReturnId = ref(0.)

// Track across subscription lifetimes to retain the first background transition.
let trackReturns = () => {
  if !trackingReturns.contents {
    trackingReturns := true
    let backgroundedAt = ref(
      getCurrentState() === Nullable.make(#background) ? Some(Date.now()) : None,
    )
    onAppStateChange(next =>
      switch (next, backgroundedAt.contents) {
      | (#background, None) => backgroundedAt := Some(Date.now())
      | (#active, Some(started)) =>
        let now = Date.now()
        let timeAway = now - started
        backgroundedAt := None
        let isSignificant = timeAway >= returnMinTimeAway
        lastAnyReturnId := lastAnyReturnId.contents + 1.
        let anyReturn = {id: lastAnyReturnId.contents, timestamp: now, timeAway, isSignificant}
        for listener of Array.asIterable(anyReturnListeners->Set.toArray) {
          if anyReturnListeners->Set.has(listener) {
            let notify = listener.notify
            notify(anyReturn)
          }
        }
        if isSignificant {
          lastReturnId := lastReturnId.contents + 1.
          let appReturn = {id: lastReturnId.contents, timestamp: now}
          for listener of Array.asIterable(returnListeners->Set.toArray) {
            if returnListeners->Set.has(listener) {
              let notify = listener.notify
              notify(appReturn)
            }
          }
        }
      | _ => ()
      }
    )->ignore
  }
}

// A separate subscription object for each listener, even if callbacks are equal.
let onAppReturnedFromBackground = callback => {
  trackReturns()
  let listener = {notify: callback}
  returnListeners->Set.add(listener)->ignore
  {remove: () => returnListeners->Set.delete(listener)->ignore}
}

let onAnyAppReturn = callback => {
  trackReturns()
  let listener = {notify: callback}
  anyReturnListeners->Set.add(listener)->ignore
  {remove: () => anyReturnListeners->Set.delete(listener)->ignore}
}

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

let useOnAppReturnedFromBackground = cb => {
  let onReturn = useNonReactiveCallback(cb)
  React.useEffect1(() => {
    let sub = onAppReturnedFromBackground(onReturn)
    Some(sub.remove)
  }, [onReturn])
}

let useOnAnyAppReturn = cb => {
  let onReturn = useNonReactiveCallback(cb)
  React.useEffect1(() => {
    let sub = onAnyAppReturn(onReturn)
    Some(sub.remove)
  }, [onReturn])
}
