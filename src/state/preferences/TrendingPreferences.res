type state = {trendingDisabled: bool, trendingVideoDisabled: bool}
type api = {setTrendingDisabled: bool => unit, setTrendingVideoDisabled: bool => unit}

let stateContext = PreferenceBooleans.createContext(
  "TrendingStateContext",
  {
    trendingDisabled: PersistedStore.defaults.trendingDisabled->Option.getOr(false),
    trendingVideoDisabled: PersistedStore.defaults.trendingVideoDisabled->Option.getOr(false),
  },
)

let apiContext = PreferenceBooleans.createContext(
  "TrendingApiContext",
  {
    setTrendingDisabled: _ => (),
    setTrendingVideoDisabled: _ => (),
  },
)

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module ApiProvider = {
  let make = React.Context.provider(apiContext)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (trendingDisabled, setTrendingDisabled) = PreferenceBooleans.useLazyBoolean(
    PersistedSchema.Key.trendingDisabled,
  )
  let (trendingVideoDisabled, setTrendingVideoDisabled) = PreferenceBooleans.useLazyBoolean(
    PersistedSchema.Key.trendingVideoDisabled,
  )
  let state = React.useMemo2(
    () => {trendingDisabled, trendingVideoDisabled},
    (trendingDisabled, trendingVideoDisabled),
  )
  let api = React.useMemo2(
    () => {setTrendingDisabled, setTrendingVideoDisabled},
    (setTrendingDisabled, setTrendingVideoDisabled),
  )
  <StateProvider value=state>
    <ApiProvider value=api>{children->Option.getOr(React.null)}</ApiProvider>
  </StateProvider>
}

let \"Provider" = make
let useTrendingSettings = () => React.useContext(stateContext)
let useTrendingSettingsApi = () => React.useContext(apiContext)
