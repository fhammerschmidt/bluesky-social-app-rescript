let stateContext = PreferenceBooleans.createContext(
  "SubtitlesStateContext",
  PersistedStore.defaults.subtitlesEnabled->Option.getOr(false),
)

let setContext = PreferenceBooleans.createContext("SubtitlesSetContext", (_: bool) => ())

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetProvider = {
  let make = React.Context.provider(setContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (value, setValue) = PreferenceBooleans.useBoolean(PersistedSchema.Key.subtitlesEnabled)
  <StateProvider value>
    <SetProvider value=setValue>{children->Option.getOr(React.null)}</SetProvider>
  </StateProvider>
}

let \"Provider" = make
let useSubtitlesEnabled = () => React.useContext(stateContext)
let useSetSubtitlesEnabled = () => React.useContext(setContext)
