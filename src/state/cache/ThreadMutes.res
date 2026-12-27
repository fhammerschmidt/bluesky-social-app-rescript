module Client = RescriptAtproto.Client

type state = Map.t<string, bool>
type setState = (string, bool) => unit
let stateContext = React.createContext((Map.make(): state))
ReactState.setContextDisplayName(stateContext, "ThreadMutesStateContext")
let setStateContext = React.createContext(((_, _) => (): setState))
ReactState.setContextDisplayName(setStateContext, "ThreadMutesSetStateContext")

module StateProvider = {
  let make = React.Context.provider(stateContext)
}

module SetStateProvider = {
  let make = React.Context.provider(setStateContext)
}

let useMutedThreads = () => React.useContext(stateContext)

let useIsThreadMuted = (uri, defaultValue) => {
  let state = React.useContext(stateContext)
  state->Map.get(uri)->Option.getOr(defaultValue->Option.getOr(false))
}

let useSetThreadMute = () => React.useContext(setStateContext)

type threadParams = {root: string}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external muteThread: Client.method<threadParams, unit> = "muteThread"

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external unmuteThread: Client.method<threadParams, unit> = "unmuteThread"

let useMigrateMutes = setThreadMute => {
  let client = ListQueryContext.useAppviewClient()
  let {currentAccount} = ListQueryContext.useSession()
  React.useEffect3(() =>
    switch currentAccount {
    | Nullable.Value(account)
      if PersistedStore.get(PersistedSchema.Key.mutedThreads)->Array.some(uri =>
        String.includes(uri, account.did)
      ) =>
      let cancelled = ref(false)
      let migrate = async () => {
        while !cancelled.contents {
          let threads = PersistedStore.get(PersistedSchema.Key.mutedThreads)
          switch threads->Array.findLast(uri => String.includes(uri, account.did)) {
          | Some(root) if root !== "" =>
            PersistedStore.write(
              PersistedSchema.Key.mutedThreads,
              threads->Array.filter(uri => uri !== root),
            )->ignore
            setThreadMute(root, true)

            (
              await client
              ->Client.call(muteThread, {root: root})
              ->JsPromise.catchUnknown(JsValue.consoleErrorReporter)
            )->ignore
          | _ => break
          }
        }
      }
      migrate()->ignore
      Some(() => cancelled := true)
    | _ => None
    }
  , (client, currentAccount, setThreadMute))
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let (state, setState) = React.useState(() => Map.make())
  let setThreadMute = React.useCallback1((uri, value) =>
    setState(prev => {
      let next = prev->Map.asIterable->Map.fromIterable
      next->Map.set(uri, value)->ignore
      next
    })
  , [setState])
  useMigrateMutes(setThreadMute)
  <StateProvider value=state>
    <SetStateProvider value=setThreadMute>{children->Option.getOr(React.null)}</SetStateProvider>
  </StateProvider>
}

let \"Provider" = make
