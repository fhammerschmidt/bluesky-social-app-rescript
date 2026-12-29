@get external healthVersion: JSON.t => unknown = "version"

let checkIsOnline = async () => {
  try {
    let controller = Abort.make()
    Timer.setTimeout(() => Abort.abort(controller), 15e3)->ignore
    let response = await Fetch.fetchNoStore(
      "https://public.api.bsky.app/xrpc/_health",
      {
        cache: #"no-store",
        signal: Abort.signal(controller),
      },
    )
    let json = await Fetch.json(response)
    JsValue.isTruthy(healthVersion(json))
  } catch {
  | _ => false
  }
}

// Loss and confirmation can both occur within one connection check, so these
// observations are independent rather than mutually exclusive phases.
let receivedNetworkLost = ref(false)
let receivedNetworkConfirmed = ref(false)
let isNetworkStateUnclear = ref(false)

Events.listenNetworkLost(() => {
  receivedNetworkLost.contents = true
  ReactQuery.Online.setOnline(false)
})->ignore

Events.listenNetworkConfirmed(() => {
  receivedNetworkConfirmed.contents = true
  ReactQuery.Online.setOnline(true)
})->ignore

let checkPromise = ref(None)

let checkIsOnlineIfNeeded = () => {
  if checkPromise.contents == None {
    receivedNetworkLost.contents = false
    receivedNetworkConfirmed.contents = false
    checkPromise.contents = Some(
      checkIsOnline()->Promise.thenResolve(nextIsOnline => {
        checkPromise.contents = None
        if (
          (nextIsOnline && receivedNetworkLost.contents) ||
            (!nextIsOnline && receivedNetworkConfirmed.contents)
        ) {
          isNetworkStateUnclear.contents = true
        }
        if !isNetworkStateUnclear.contents {
          ReactQuery.Online.setOnline(nextIsOnline)
        }
      }),
    )
  }
}

Timer.setInterval(() => {
  if (
    NativeApi.AppState.currentState === Nullable.make(#active) &&
      (!ReactQuery.Online.isOnline() || isNetworkStateUnclear.contents)
  ) {
    checkIsOnlineIfNeeded()
  }
}, 2000.0)->ignore

ReactQuery.Focus.setEventListener(onFocus =>
  if AppEnv.isNative {
    let subscription = NativeApi.AppState.addChangeListener(status =>
      ReactQuery.Focus.setFocused(status === #active)
    )
    Some(() => NativeApi.AppState.remove(subscription))
  } else {
    switch BrowserGeometry.windowIfPresent {
    | Some(window) if JsValue.isTruthy(BrowserNavigation.addEventListenerValue(window)) =>
      // Both focus and visibility events matter for stale browser queries.
      let handler = () => onFocus()
      BrowserNavigation.addFocusListener(window, #focus, handler, false)
      BrowserNavigation.addFocusListener(window, #visibilitychange, handler, false)
      Some(
        () => {
          BrowserNavigation.removeFocusListener(window, #visibilitychange, handler)
          BrowserNavigation.removeFocusListener(window, #focus, handler)
        },
      )
    | _ => None
    }
  }
)

let createQueryClient = () =>
  ReactQuery.makeApplicationClient({
    defaultOptions: {
      queries: {
        // Opt in to focus refetch case by case; broad refetch breaks certain feeds.
        refetchOnWindowFocus: false,
        // Preserve first-seen object identity rather than structurally sharing data.
        structuralSharing: false,
        // Queries fail early unless explicitly configured to retry.
        retry: false,
      },
    },
  })

let dehydrateOptions: ReactQueryPersistence.dehydrateOptions = {
  shouldDehydrateMutation: _ => false,
  shouldDehydrateQuery: query =>
    (StructuredQueryKey.isQueryPersisted(query.queryKey) ||
    FollowingSnapshot.isFollowingSnapshotQuery(query :> FollowingSnapshot.queryHash)) &&
      query.state.status === #success,
}

@val @scope("JSON")
external parsePersistedClient: string => Nullable.t<FollowingSnapshot.persistedClient> = "parse"

type props = {children: React.element, currentDid: option<string>}

module QueryProviderInner = {
  @react.componentWithProps
  let make = ({children, currentDid}: props) => {
    let (initialDid, _) = ReactState.useDataDispatchState(currentDid)
    if currentDid !== initialDid {
      JsExn.throw(
        JsError.make("Something is very wrong. Expected did to be stable due to key above."),
      )
    }

    // Scope both client and persister to the account-specific keyed tree.
    let (queryClient, _) = ReactState.useLazyDataDispatchState(createQueryClient)
    let (persistOptions, _) = ReactState.useLazyDataDispatchState(() => {
      let did = currentDid->Option.getOr("logged-out")
      let storage = PersistedQueryStorage.createPersistedQueryStorage(did)
      let persister = ReactQueryPersistence.createSerializedAsyncStoragePersister({
        storage,
        key: "queryClient-" ++ did,
        serialize: client =>
          JsObject.stringify(JsValue.toUnknown(FollowingSnapshot.saveFollowingSnapshot(client))),
        deserialize: cached =>
          FollowingSnapshot.loadFollowingSnapshot(parsePersistedClient(cached), None),
      })
      {ReactQueryPersistence.persister, dehydrateOptions, buster: AppEnv.appVersion}
    })
    // The disabled browser debug query-client assignment was removed: exposing
    // it caused OOMs with TanStack Query.
    <ReactQueryPersistence.Provider client=queryClient persistOptions>
      {children}
    </ReactQueryPersistence.Provider>
  }
}

@react.componentWithProps
let make = ({children, currentDid}: props) =>
  // The key and data prop must agree so cache never leaks between accounts.
  <QueryProviderInner key=?currentDid currentDid>{children}</QueryProviderInner>

let \"QueryProvider" = make
