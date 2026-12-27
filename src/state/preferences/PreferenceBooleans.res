type optionalKey = [
  | #largeAltBadgeEnabled
  | #useInAppBrowser
  | #disableHaptics
  | #disableAutoplay
  | #kawaii
  | #hasCheckedForStarterPack
  | #subtitlesEnabled
  | #trendingDisabled
  | #trendingVideoDisabled
]

type defaults = {
  requireAltTextEnabled: bool,
  largeAltBadgeEnabled: option<bool>,
  useInAppBrowser: option<bool>,
  disableHaptics: option<bool>,
  disableAutoplay: option<bool>,
  kawaii: option<bool>,
  hasCheckedForStarterPack: option<bool>,
  subtitlesEnabled: option<bool>,
  trendingDisabled: option<bool>,
  trendingVideoDisabled: option<bool>,
}

@module("#/state/persisted") external defaults: defaults = "defaults"
@module("#/state/persisted") external getRequired: [#requireAltTextEnabled] => bool = "get"
@module("#/state/persisted") external get: optionalKey => option<bool> = "get"

@module("#/state/persisted")
external writeRequired: ([#requireAltTextEnabled], bool) => promise<unit> = "write"

@module("#/state/persisted") external write: (optionalKey, option<bool>) => promise<unit> = "write"

@module("#/state/persisted")
external onRequiredUpdate: ([#requireAltTextEnabled], bool => unit) => unit => unit = "onUpdate"

@module("#/state/persisted")
external onUpdate: (optionalKey, option<bool> => unit) => unit => unit = "onUpdate"

let createContext = (name, value) => {
  let context = React.createContext(value)
  ReactState.setContextDisplayName(context, name)
  context
}

let useRequired = () => {
  let (state, setState) = ReactState.useBoolState(getRequired(#requireAltTextEnabled))
  let set = React.useCallback1(value => {
    setState(value)
    writeRequired(#requireAltTextEnabled, value)->ignore
  }, [setState])
  React.useEffect1(() => Some(onRequiredUpdate(#requireAltTextEnabled, setState)), [set])
  (state, set)
}

let useOptional = key => {
  let (state, setState) = ReactState.useOptionalBoolState(get(key))
  let set = React.useCallback2(value => {
    setState(value)
    write(key, value)->ignore
  }, (key, setState))
  React.useEffect1(() => Some(onUpdate(key, setState)), [set])
  (state, set)
}

let useBoolean = key => {
  let (state, setState) = ReactState.useBoolState(get(key)->Option.getOr(false))
  let set = React.useCallback2(value => {
    setState(value)
    write(key, Some(value))->ignore
  }, (key, setState))
  React.useEffect1(() => Some(onUpdate(key, next => setState(next->Option.getOr(false)))), [set])
  (state, set)
}

let useLazyBoolean = key => {
  let (state, setState) = ReactState.useLazyBoolState(() => get(key)->Option.getOr(false))
  let set = React.useCallback2(value => {
    setState(value)
    write(key, Some(value))->ignore
  }, (key, setState))
  React.useEffect2(
    () => Some(onUpdate(key, next => setState(next->Option.getOr(false)))),
    (key, setState),
  )
  (state, set)
}
