type preference = [#show | #hide]
type state = option<dict<preference>>
type setter = (EmbedPlayer.source, option<preference>) => unit
type missing = {}
@unboxed type availableSetter = Missing(missing) | Set(setter)
@module("#/state/persisted") @scope("defaults") external defaultValue: state = "externalEmbeds"
@module("#/state/persisted") external get: [#externalEmbeds] => state = "get"
@module("#/state/persisted") external write: ([#externalEmbeds], state) => promise<unit> = "write"

@module("#/state/persisted")
external onUpdate: ([#externalEmbeds], state => unit) => unit => unit = "onUpdate"

@set_index external setPreference: (dict<preference>, string, option<preference>) => unit = ""
let stateContext = PreferenceBooleans.createContext("ExternalEmbedsPrefsStateContext", defaultValue)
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
  let (state, updateState) = ReactState.OptionalDictUpdate.useState(get(#externalEmbeds))
  let set = React.useCallback1((source, value) =>
    updateState(
      Modify(
        previous => {
          write(#externalEmbeds, Some(copyWithPreference(previous, source, value)))->ignore
          Some(copyWithPreference(previous, source, value))
        },
      ),
    )
  , [updateState])
  React.useEffect1(() => Some(
    onUpdate(#externalEmbeds, next =>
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
