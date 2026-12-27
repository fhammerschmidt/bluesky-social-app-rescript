type appReturn = {id: float, timestamp: float}
type anyAppReturn = {id: float, timestamp: float, timeAway: float, isSignificant: bool}
type subscription = {remove: unit => unit}
let getCurrentState: unit => Nullable.t<NativeApi.AppState.status>
let onAppStateChange: (NativeApi.AppState.status => unit) => NativeApi.AppState.subscription
let useOnAppStateChange: (NativeApi.AppState.status => unit) => unit
let useAppState: unit => Nullable.t<NativeApi.AppState.status>
let \"RETURN_MIN_TIME_AWAY": float
let onAppReturnedFromBackground: (appReturn => unit) => subscription
let useOnAppReturnedFromBackground: (appReturn => unit) => unit
let onAnyAppReturn: (anyAppReturn => unit) => subscription
let useOnAnyAppReturn: (anyAppReturn => unit) => unit
