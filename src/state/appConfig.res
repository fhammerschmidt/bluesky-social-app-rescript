let qc = ReactQuery.makeClient()
let appConfigQueryKey = ["app-config"]
@module("#/state/queries") @scope(("STALE", "MINUTES")) external oneMinute: float = "ONE"

// The installed app-config worker returns this exact JSON shape; retain unknown
// fields and object identity at the foreign response boundary.
type exceptionEntry = {did: string, allow: array<string>}
type liveNow = {allow: array<string>, exceptions: array<exceptionEntry>}
type response = {liveNow: liveNow}

let defaultResponse: response = {liveNow: {allow: [], exceptions: []}}
let \"DEFAULT_APP_CONFIG_RESPONSE" = defaultResponse

@send external configJson: Fetch.response => promise<Null.t<response>> = "json"
let fetchAppConfigPromise = ref(None)

let requestConfig = async () => {
  let response = await Fetch.fetchUrl(AppEnv.appConfigUrl ++ "/config")
  if !Fetch.ok(response) {
    JsExn.throw(JsError.make(await Fetch.text(response)))
  }
  await configJson(response)
}

// Every concurrent caller awaits the same request and clears it in its own
// native finally. Use the existing raw-reason-preserving await boundary.
let fetchAppConfig = NativeControl.createPreparedAwaitRecoveryWithOptions(
  () => (),
  () => None,
  (_, _) => (),
  () =>
    switch fetchAppConfigPromise.contents {
    | Some(pending) => pending
    | None =>
      let pending = requestConfig()
      fetchAppConfigPromise.contents = Some(pending)
      pending
    },
  (_, value) => value,
  (_, reason) => JsExn.throw(reason),
  {guardPreparation: true, onFinally: _ => fetchAppConfigPromise.contents = None},
)

let context = React.createContext(defaultResponse)

module ContextProvider = {
  let make = React.Context.provider(context)
}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  React.useEffect0(() => {
    ReactQuery.mount(qc)
    Some(() => ReactQuery.unmount(qc))
  })
  let query = ReactQuery.useDedicatedPollingQuery(
    {
      staleTime: HandleQueries.fiveMinutes,
      queryKey: appConfigQueryKey,
      refetchInterval: query =>
        query.state.status === #error ? oneMinute : HandleQueries.fiveMinutes,
      queryFn: JsPromise.assimilatedAsync(async () => fetchAppConfig()),
    },
    qc,
  )
  let data = switch query->ReactQuery.fullDataObserved {
  | Nullable.Value(Null.Value(value)) => value
  | _ => defaultResponse
  }
  <ContextProvider value=data>{children->Option.getOr(ReactElements.undefined)}</ContextProvider>
}

let \"Provider" = make

let prefetchAppConfig = async () => {
  try {
    let data = await fetchAppConfig()
    switch data {
    | Null.Value(value) if JsValue.isTruthy(value) =>
      ReactQuery.setQueryData(qc, appConfigQueryKey, value)->ignore
    | _ => ()
    }
  } catch {
  | _ => ()
  }
}

let useAppConfig = () => {
  let ctx = React.useContext(context)
  if !JsValue.isTruthy(ctx) {
    JsExn.throw(JsError.make("useAppConfig must be used within a Provider"))
  }
  ctx
}
