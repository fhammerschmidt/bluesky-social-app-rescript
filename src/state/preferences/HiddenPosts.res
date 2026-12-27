type state = option<array<string>>
type uriArgs = {uri: string}
type api = {hidePost: uriArgs => unit, unhidePost: uriArgs => unit}

let stateContext = PreferenceBooleans.createContext(
  "HiddenPostsStateContext",
  PersistedStore.defaults.hiddenPosts,
)

let apiContext = PreferenceBooleans.createContext(
  "HiddenPostsApiContext",
  {
    hidePost: _ => (),
    unhidePost: _ => (),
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
  let (state, setState) = ReactState.useOptionalArrayState(
    PersistedStore.get(PersistedSchema.Key.hiddenPosts),
  )
  let update = React.useCallback1(change => {
    let next = change(PersistedStore.get(PersistedSchema.Key.hiddenPosts))
    setState(next)
    PersistedStore.write(PersistedSchema.Key.hiddenPosts, next)->ignore
  }, [setState])
  let api = React.useMemo1(() => {
    hidePost: ({uri}) => update(posts => Some(Array.concat(posts->Option.getOr([]), [uri]))),
    unhidePost: ({uri}) =>
      update(posts => Some(Array.filter(posts->Option.getOr([]), post => post !== uri))),
  }, [update])
  React.useEffect1(
    () => Some(PersistedStore.onUpdate(PersistedSchema.Key.hiddenPosts, setState)),
    [update],
  )
  <StateProvider value=state>
    <ApiProvider value=api>{children->Option.getOr(React.null)}</ApiProvider>
  </StateProvider>
}

let \"Provider" = make
let useHiddenPosts = () => React.useContext(stateContext)
let useHiddenPostsApi = () => React.useContext(apiContext)
