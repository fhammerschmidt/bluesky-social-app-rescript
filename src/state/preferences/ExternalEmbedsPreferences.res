type preference = PersistedSchema.embedPreference
type state = option<dict<preference>>
type setter = (EmbedPlayer.source, option<preference>) => unit
type missing = {}
@unboxed type availableSetter = Missing(missing) | Set(setter)

@set_index external setPreference: (dict<preference>, string, option<preference>) => unit = ""

let stateContext = PreferenceBooleans.createContext(
  "ExternalEmbedsPrefsStateContext",
  PersistedStore.defaults.externalEmbeds,
)

let setContext = PreferenceBooleans.createContext("ExternalEmbedsPrefsSetContext", Missing({}))

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

let copyWithPreference = (previous, source: EmbedPlayer.source, value) => {
  let next = JsObject.copy(previous->Option.getOr(dict{}))
  setPreference(next, source :> string, value)
  next
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (state, updateState) = ReactState.OptionalDictUpdate.useState(
    PersistedStore.get(PersistedSchema.Key.externalEmbeds),
  )
  let set = React.useCallback1((source, value) =>
    updateState(
      Modify(
        previous => {
          PersistedStore.write(
            PersistedSchema.Key.externalEmbeds,
            Some(copyWithPreference(previous, source, value)),
          )->ignore
          Some(copyWithPreference(previous, source, value))
        },
      ),
    )
  , [updateState])
  React.useEffect1(() => Some(
    PersistedStore.onUpdate(PersistedSchema.Key.externalEmbeds, next =>
      switch next {
      | Some(value) => updateState(Set(value))
      | None => updateState(Clear)
      }
    ),
  ), [set])
  <StateProvider value=state>
    <SetProvider value={Set(set)}>{children->Option.getOr(React.null)}</SetProvider>
  </StateProvider>
}

let \"Provider" = make
let useExternalEmbedsPrefs = () => React.useContext(stateContext)
let useSetExternalEmbedPref = () => React.useContext(setContext)
