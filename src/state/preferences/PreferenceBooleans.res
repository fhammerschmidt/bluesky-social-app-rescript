module Key = PersistedSchema.Key

let createContext = (name, value) => {
  let context = React.createContext(value)
  ReactState.setContextDisplayName(context, name)
  context
}

let useRequired = () => {
  let (state, setState) = ReactState.useBoolState(PersistedStore.get(Key.requireAltTextEnabled))
  let set = React.useCallback1(value => {
    setState(value)
    PersistedStore.write(Key.requireAltTextEnabled, value)->ignore
  }, [setState])
  React.useEffect1(() => Some(PersistedStore.onUpdate(Key.requireAltTextEnabled, setState)), [set])
  (state, set)
}

let useOptional = key => {
  let (state, setState) = ReactState.useOptionalBoolState(PersistedStore.get(key))
  let set = React.useCallback2(value => {
    setState(value)
    PersistedStore.write(key, value)->ignore
  }, (key, setState))
  React.useEffect1(() => Some(PersistedStore.onUpdate(key, setState)), [set])
  (state, set)
}

let useBoolean = key => {
  let (state, setState) = ReactState.useBoolState(PersistedStore.get(key)->Option.getOr(false))
  let set = React.useCallback2(value => {
    setState(value)
    PersistedStore.write(key, Some(value))->ignore
  }, (key, setState))
  React.useEffect1(
    () => Some(PersistedStore.onUpdate(key, next => setState(next->Option.getOr(false)))),
    [set],
  )
  (state, set)
}

let useLazyBoolean = key => {
  let (state, setState) = ReactState.useLazyBoolState(() =>
    PersistedStore.get(key)->Option.getOr(false)
  )
  let set = React.useCallback2(value => {
    setState(value)
    PersistedStore.write(key, Some(value))->ignore
  }, (key, setState))
  React.useEffect2(
    () => Some(PersistedStore.onUpdate(key, next => setState(next->Option.getOr(false)))),
    (key, setState),
  )
  (state, set)
}
