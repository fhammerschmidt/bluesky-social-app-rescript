module Client = RescriptAtproto.Client
module Age = RescriptAtproto.AgeAssurance
module Server = AgeAssuranceServerDataUi
module Boundary = AgeAssuranceDataBoundary
module Logger = AgeAssuranceLogger

type didInput = {did: string}
type clientInput = Boundary.clientInput
type accountInput = Boundary.accountInput
type requiredData = Boundary.requiredData
type signalsMap = dict<ExpoAgeRange.response>

@val external infinity: float = "Infinity"

// The dedicated age-assurance cache has manual GC. Device signals cannot be
// recovered without prompting again, so hydration must not expire them.
let queryClient = ReactQuery.Dedicated.makeConfiguredClient({
  defaultOptions: {queries: {gcTime: infinity}},
})

let persister = ReactQueryPersistence.createAsyncStoragePersister({
  storage: Boundary.createStorage("age-assurance"),
  key: "age-assurance-query-client",
})

let (_, cacheHydrationPromise) = ReactQueryPersistence.persistQueryClient({
  queryClient,
  persister,
  maxAge: infinity,
})

type createdAtInput = {did: string, createdAt: string}
let createdAtCache = Map.make()

let setCreatedAtForDid = ({did, createdAt}: createdAtInput) =>
  Map.set(createdAtCache, did, createdAt)->ignore

type birthdateInput = {did: string, birthdate: string}
let birthdateCache = Map.make()

let setBirthdateForDid = ({did, birthdate}: birthdateInput) =>
  Map.set(birthdateCache, did, birthdate)->ignore

let warn = (message, reason) =>
  Logger.warnWithDetails(
    Logger.logger,
    message,
    {"safeMessage": JsPromise.rawMessage(reason)},
  )->ignore

let debug = message => Logger.debugMessage(Logger.logger, message)->ignore

// Config is public and deliberately uses the process-wide unauthenticated client.
let configQueryKey = ["config"]
@unboxed type configReturn = Config(Age.config) | PendingConfig(JsPromise.nativePromise<Age.config>)
external nativePromise: promise<'a> => JsPromise.nativePromise<'a> = "%identity"

external assimilateConfig: (unit => promise<configReturn>) => unit => promise<Age.config> =
  "%identity"

@unboxed
type stateReturn =
  | State(Server.serverData)
  | @as(null) MissingState
  | PendingState(JsPromise.nativePromise<Null.t<Server.serverData>>)

external assimilateState: (clientInput => promise<stateReturn>) => clientInput => promise<
  Null.t<Server.serverData>,
> = "%identity"

@unboxed
type requiredReturn =
  Required(requiredData) | PendingRequired(JsPromise.nativePromise<requiredData>)

external assimilateRequired: (accountInput => promise<requiredReturn>) => accountInput => promise<
  requiredData,
> = "%identity"

let getConfig = assimilateConfig(async () =>
  if Boundary.debugEnabled {
    PendingConfig(Boundary.debugResolve(Boundary.debugConfig)->nativePromise)
  } else {
    let config = await Client.callWithoutParams(
      Boundary.publicAppviewClient(),
      Boundary.configMethod,
    )
    Config(config)
  }
)

let getConfigFromCache = (): option<Age.config> =>
  ReactQuery.Dedicated.getQueryDataOptional(queryClient, configQueryKey)

let configPrefetchPromise = ref(None)

let prefetchConfig = () => {
  switch configPrefetchPromise.contents {
  | Some(_) => debug("prefetchAgeAssuranceConfig: already in progress")
  | None =>
    let run = async () => {
      await cacheHydrationPromise
      switch getConfigFromCache() {
      | Some(config) if JsValue.isTruthy(config) => debug("prefetchAgeAssuranceConfig: using cache")
      | _ =>
        let fetch = NativeControl.createAwaitFinallyGuardWithSuccess(
          () => (),
          () => {
            debug("prefetchAgeAssuranceConfig: resolving...")
            Boundary.networkRetry(3.0, getConfig)
          },
          reason => warn("prefetchAgeAssuranceConfig: failed", reason),
          () => (),
          config => ReactQuery.setQueryData(queryClient, configQueryKey, config)->ignore,
        )
        await fetch()
      }
    }
    configPrefetchPromise.contents = Some(run())
  }
}

let refetchConfig = async () => {
  debug("refetchConfig: fetching...")
  let config = await getConfig()
  ReactQuery.setQueryData(queryClient, configQueryKey, config)->ignore
  config
}

let useConfigQuery = () =>
  ReactQuery.Dedicated.useCustomInitialValueQuery(
    {
      staleTime: Boundary.isDev ? 5_000.0 : 3_600_000.0,
      initialData: getConfigFromCache(),
      initialDataUpdatedAt: () =>
        ReactQuery.Dedicated.getQueryState(queryClient, configQueryKey)->Option.map(state =>
          state.dataUpdatedAt
        ),
      queryKey: configQueryKey,
      queryFn: JsPromise.assimilatedAsync(async () => {
        debug("useConfigQuery: fetching config")
        getConfig()
      }),
    },
    queryClient,
  )

// State is nullable when the current account has no usable geolocation. It is
// deliberately not undefined at the TanStack queryFn boundary.
let createServerStateQueryKey = ({did}: didInput) => ["serverState", did]
let serverKey = did => [Nullable.make("serverState"), did]

let getServerState = assimilateState(async ({appviewClient}: clientInput) => {
  switch (Boundary.debugEnabled, Boundary.debugServerState) {
  | (true, Some(serverState)) if JsValue.isTruthy(serverState) =>
    PendingState(Boundary.debugResolve(Null.make(serverState))->nativePromise)
  | _ =>
    switch Boundary.getGeolocation(["mergedGeolocation"])->Nullable.toOption {
    | Some(geolocation) =>
      switch GeolocationTypes.countryCode(geolocation)->Nullable.toOption {
      | Some(countryCode) if countryCode !== "" =>
        let data = await Client.call(
          appviewClient,
          Boundary.stateMethod,
          {countryCode, regionCode: geolocation.regionCode},
        )
        let rawDid = Client.did(appviewClient)
        let did = Nullable.toOption(rawDid)
        switch (Nullable.toOption(data), did) {
        | (Some(data), Some(did)) if did !== "" && Map.has(createdAtCache, did) =>
          Boundary.setAccountCreatedAt(data.metadata, Map.get(createdAtCache, did))
        | _ => ()
        }
        switch Nullable.toOption(data) {
        | Some(data) => State(data)
        | None => MissingState
        }
      | _ =>
        Logger.error(Logger.logger, "getServerState: missing geolocation countryCode")->ignore
        MissingState
      }
    | _ =>
      Logger.error(Logger.logger, "getServerState: missing geolocation countryCode")->ignore
      MissingState
    }
  }
})

let getServerStateFromCache = (input: didInput): Nullable.t<Server.serverData> =>
  ReactQuery.getQueryData(queryClient, createServerStateQueryKey(input))

let prefetchServerState = async ({appviewClient}: clientInput) => {
  switch Client.did(appviewClient)->Nullable.toOption {
  | Some(did) if did !== "" =>
    await cacheHydrationPromise
    switch getServerStateFromCache({did: did})->Nullable.toOption {
    | Some(_) => debug("prefetchServerState: using cache")
    | None =>
      let fetch = NativeControl.createAwaitFinallyGuardWithSuccess(
        () => (),
        () => {
          debug("prefetchServerState: resolving...")
          Boundary.networkRetry(3.0, () => getServerState({appviewClient: appviewClient}))
        },
        reason => warn("prefetchServerState: failed", reason),
        () => (),
        result =>
          switch Null.toOption(result) {
          | Some(result) =>
            ReactQuery.setQueryData(
              queryClient,
              createServerStateQueryKey({did: did}),
              result,
            )->ignore
          | None => ()
          },
      )
      await fetch()
    }
  | _ => ()
  }
}

let refetchServerState = async ({appviewClient}: clientInput) => {
  switch Client.did(appviewClient)->Nullable.toOption {
  | Some(did) if did !== "" =>
    debug("refetchServerState: fetching...")
    let result = await Boundary.networkRetry(3.0, () =>
      getServerState({appviewClient: appviewClient})
    )
    switch Null.toOption(result) {
    | Some(result) =>
      ReactQuery.setQueryData(queryClient, createServerStateQueryKey({did: did}), result)->ignore
    | None => ()
    }
    switch Null.toOption(result) {
    | Some(result) => Nullable.make(result)
    | None => Nullable.null
    }
  | _ => Nullable.undefined
  }
}

let usePatchServerState = () => {
  let {currentAccount} = ListQueryContext.useSession()
  React.useCallback1((next: Age.serverState) => {
    switch Nullable.toOption(currentAccount) {
    | Some({did}) =>
      let prev = getServerStateFromCache({did: did})
      let merged = Boundary.mergeServerState(prev, next)
      ReactQuery.setQueryData(queryClient, createServerStateQueryKey({did: did}), merged)->ignore
    | _ => ()
    }
  }, [currentAccount])
}

let useServerStateQuery = () => {
  let appviewClient = ListQueryContext.useAppviewClient()
  let rawDid = Client.did(appviewClient)
  let did = Nullable.toOption(rawDid)
  let query = ReactQuery.Dedicated.useCustomInitialQuery(
    {
      enabled: JsValue.isTruthy(did),
      initialData: () =>
        switch did {
        | Some(did) if did !== "" =>
          Boundary.cacheStateAsOptionalNull(getServerStateFromCache({did: did}))
        | _ => None
        },
      queryKey: serverKey(rawDid),
      queryFn: JsPromise.assimilatedAsync(async () =>
        getServerState({appviewClient: appviewClient})
      ),
    },
    queryClient,
  )
  let refetch = React.useMemo1(() => Debounce.noArgs(query.refetch, 100), [query.refetch])
  let isAssured = switch query.data {
  | Some(result) =>
    switch Null.toOption(result) {
    | Some(data) =>
      switch Boundary.optionalServerState(data)->Nullable.toOption {
      | Some({status: "assured"}) => true
      | _ => false
      }
    | None => false
    }
  | None => false
  }
  React.useEffect3(() => Some(
    ReactQuery.Dedicated.subscribeFocus(() => {
      switch did {
      | Some(did) if did !== "" && ReactQuery.Dedicated.isFocused() =>
        let config = getConfigFromCache()
        let geolocation = Boundary.getGeolocation(["mergedGeolocation"])->Nullable.toOption
        let required = switch (config, geolocation) {
        | (Some(config), Some(geolocation)) =>
          AgeAssuranceUtil.getAgeAssuranceRegionConfigForGeolocation(config, geolocation)
          ->Nullable.toOption
          ->Option.isSome
        | _ => false
        }
        if !isAssured && required {
          refetch()->ignore
        }
      | _ => ()
      }
    }),
  ), (did, refetch, isAssured))
  query
}

// Other required data, including account password fallback and optimistic cache.
let shouldRetry = (failureCount, error) =>
  failureCount < 2.0 && Boundary.isRetryableRequestError(error)

let createOtherRequiredDataQueryKey = ({did}: didInput) => ["otherRequiredData", did]
let otherKey = did => [Nullable.make("otherRequiredData"), did]

let getOtherRequiredData = assimilateRequired(async ({accountClient}: accountInput) =>
  if Boundary.debugEnabled {
    PendingRequired(Boundary.debugResolve(Boundary.debugOtherRequiredData)->nativePromise)
  } else {
    let did = Client.did(accountClient)
    let (prefs, actorDeclaration) = await Promise.all2((
      Client.callWithoutParams(accountClient, BskyPreferences.getPreferences),
      ActorDeclaration.fetchActorDeclarationRecord({
        client: accountClient,
        did: ?Nullable.toOption(did),
      }),
    ))
    let birthdate = switch prefs.birthDate->Nullable.toOption {
    | Some(date) => Some(Date.toISOString(date))
    | None =>
      switch prefs.declaredAge->Nullable.toOption {
      | Some({isOverAge18: true}) => Some(AgeAssuranceUtil.getBirthdateStringFromAge(18.0))
      | Some({isOverAge16: true}) => Some(AgeAssuranceUtil.getBirthdateStringFromAge(16.0))
      | Some({isOverAge13: true}) => Some(AgeAssuranceUtil.getBirthdateStringFromAge(13.0))
      | _ => None
      }
    }
    let birthdate = switch Nullable.toOption(did) {
    | Some(did) if did !== "" && Map.has(birthdateCache, did) => Map.get(birthdateCache, did)
    | _ => birthdate
    }
    switch birthdate {
    | Some(birthdate)
      if birthdate !== "" &&
      !AgeAssuranceUtil.isLegacyBirthdateBug(birthdate) &&
      !Boundary.hasSnoozedBirthdate(did) =>
      Boundary.snoozeBirthdate(did)
    | _ => ()
    }
    Required(({birthdate, ?actorDeclaration}: requiredData))
  }
)

let getOtherRequiredDataFromCache = (input: didInput): option<requiredData> =>
  ReactQuery.Dedicated.getQueryDataOptional(queryClient, createOtherRequiredDataQueryKey(input))

type declarationInput = {did: string, actorDeclaration: ActorDeclaration.declaration}

let setOtherRequiredDataActorDeclarationCache = ({did, actorDeclaration}: declarationInput) => {
  let prev = getOtherRequiredDataFromCache({did: did})
  let next = Boundary.mergeActorDeclaration(prev, actorDeclaration)
  ReactQuery.setQueryData(queryClient, createOtherRequiredDataQueryKey({did: did}), next)->ignore
}

let prefetchOtherRequiredData = async ({accountClient}: accountInput) => {
  switch Client.did(accountClient)->Nullable.toOption {
  | Some(did) if did !== "" =>
    await cacheHydrationPromise
    switch getOtherRequiredDataFromCache({did: did}) {
    | Some(_) => debug("prefetchOtherRequiredData: using cache")
    | None =>
      let fetch = NativeControl.createAwaitGuard(
        () => {
          debug("prefetchOtherRequiredData: resolving...")
          ReactQuery.Dedicated.fetchRetryQuery(
            queryClient,
            {
              retry: shouldRetry,
              queryKey: createOtherRequiredDataQueryKey({did: did}),
              queryFn: () => getOtherRequiredData({accountClient: accountClient}),
            },
          )
        },
        () => (),
        reason => warn("prefetchOtherRequiredData: failed", reason),
      )
      await fetch()
    }
  | _ => ()
  }
}

let usePatchOtherRequiredData = () => {
  let {currentAccount} = ListQueryContext.useSession()
  React.useCallback1((next: requiredData) =>
    switch Nullable.toOption(currentAccount) {
    | Some({did}) =>
      let prev = getOtherRequiredDataFromCache({did: did})
      let merged = Boundary.mergeOtherRequiredData(prev, next)
      ReactQuery.setQueryData(
        queryClient,
        createOtherRequiredDataQueryKey({did: did}),
        merged,
      )->ignore
    | _ => ()
    }
  , [currentAccount])
}

let useOtherRequiredDataQuery = () => {
  let accountClient = ListQueryContext.usePdsClient()
  let rawDid = Client.did(accountClient)
  let did = Nullable.toOption(rawDid)
  ReactQuery.Dedicated.useCustomRetryQuery(
    {
      retry: shouldRetry,
      enabled: JsValue.isTruthy(did),
      initialData: () =>
        switch did {
        | Some(did) if did !== "" => getOtherRequiredDataFromCache({did: did})
        | _ => None
        },
      queryKey: otherKey(rawDid),
      retryOnMount: false,
      queryFn: JsPromise.assimilatedAsync(async () =>
        getOtherRequiredData({accountClient: accountClient})
      ),
    },
    queryClient,
  )
}

// Device signals stay local and region-bound. The disabled query must never
// prompt the OS on launch or focus; only the explicit grant path requests them.
let createDeviceSignalsQueryKey = ({did}: didInput) => ["device-signals", did]
let deviceKey = did => [Nullable.make("device-signals"), did]

// The existing native await helper keeps the actual SDK rejection reason unmodified.
let requestDeviceSignals = NativeControl.createPreparedAwaitRecovery(
  () => (),
  _ => None,
  (_, _) => (),
  () => ExpoAgeRange.requestAgeRange({threshold1: 13.0, threshold2: 16.0, threshold3: 18.0}),
  (_, response) => Some(response),
  (_, reason) => {
    Logger.errorRawDetails(
      Logger.logger,
      "getDeviceSignals: failed to get device signals",
      {"safeMessage": JsPromise.rawMessage(reason)},
    )->ignore
    None
  },
)

let debugDeviceSignals = JsPromise.assimilatedAsync(async () =>
  Boundary.debugResolve(Boundary.debugDeviceSignals)
)

let getDeviceSignals = () =>
  if Boundary.debugEnabled && Boundary.useMockDeviceSignals {
    debugDeviceSignals()
  } else if !AgeAssuranceConstants.deviceSignalsSupported {
    Promise.resolve(None)
  } else {
    requestDeviceSignals()
  }

let getDeviceSignalsMapFromCache = (input: didInput): option<signalsMap> =>
  ReactQuery.Dedicated.getQueryDataOptional(queryClient, createDeviceSignalsQueryKey(input))

type regionInput = {did: string, region: Age.region}

let getDeviceSignalsFromCacheForRegion = ({did, region}: regionInput) => {
  let key = AgeAssuranceUtil.createRegionKey(region :> Age.regionKey)
  getDeviceSignalsMapFromCache({did: did})->Option.flatMap(map =>
    JsValue.isTruthy(map) ? Dict.get(map, key) : None
  )
}

type regionSignals = {did: string, region: Age.regionKey, signals: ExpoAgeRange.response}

let setDeviceSignalsForRegion = ({did, region, signals}: regionSignals) => {
  let key = AgeAssuranceUtil.createRegionKey(region)
  ReactQuery.updateQueryData(queryClient, createDeviceSignalsQueryKey({did: did}), prev =>
    Nullable.make(Boundary.mergeDeviceSignals(prev, key, signals))
  )->ignore
}

let prefetchDeviceSignals = async ({appviewClient}: clientInput) => {
  switch Client.did(appviewClient)->Nullable.toOption {
  | Some(did) if did !== "" =>
    await cacheHydrationPromise
    let cached = getDeviceSignalsMapFromCache({did: did})
    let status = Option.isSome(cached) ? "restored from cache" : "no cache"
    Logger.debug(Logger.logger, `prefetchDeviceSignals: ${status}`, cached)->ignore
  | _ => ()
  }
}

let useDeviceSignalsQuery = () => {
  let appviewClient = ListQueryContext.useAppviewClient()
  let rawDid = Client.did(appviewClient)
  let {data: config} = useConfigQuery()
  let geolocation = Boundary.useGeolocation()
  let regionKey =
    config
    ->Option.flatMap(config =>
      JsValue.isTruthy(config)
        ? AgeAssuranceUtil.getAgeAssuranceRegionConfigForGeolocation(
            config,
            geolocation,
          )->Nullable.toOption
        : None
    )
    ->Option.map(region => AgeAssuranceUtil.createRegionKey(region :> Age.regionKey))
  let cached = ReactQuery.Dedicated.getQueryDataOptional(queryClient, deviceKey(rawDid))
  ReactQuery.Dedicated.useCustomSelectedQuery(
    {
      enabled: false,
      initialData: cached,
      queryKey: deviceKey(rawDid),
      queryFn: () => ReactQuery.Dedicated.getQueryDataOptional(queryClient, deviceKey(rawDid)),
      select: (map: signalsMap) =>
        JsValue.isTruthy(map)
          ? regionKey->Option.flatMap(key => key !== "" ? Dict.get(map, key) : None)
          : None,
    },
    queryClient,
  )
}

type prefetchInput = {appviewClient: Client.t, accountClient: Client.t}

let prefetchAgeAssuranceServerData = ({appviewClient, accountClient}: prefetchInput) =>
  JsPromise.allSettledOptional([
    configPrefetchPromise.contents,
    Some(prefetchServerState({appviewClient: appviewClient})),
    Some(prefetchOtherRequiredData({accountClient: accountClient})),
    Some(prefetchDeviceSignals({appviewClient: appviewClient})),
  ])

let clearAgeAssuranceServerDataForDid = ({did}: didInput) => {
  debug(`clearAgeAssuranceServerDataForDid: ${did}`)
  ReactQuery.Dedicated.removeQueries(
    queryClient,
    {queryKey: createServerStateQueryKey({did: did}), exact: true},
  )
  ReactQuery.Dedicated.removeQueries(
    queryClient,
    {queryKey: createOtherRequiredDataQueryKey({did: did}), exact: true},
  )
}

let clearAgeAssuranceServerDataForAll = () => {
  debug("clearAgeAssuranceServerDataForAll")
  ReactQuery.Dedicated.clear(queryClient)
}

let ageAssuranceServerDataContext = React.createContext(
  (
    {
      config: None,
      state: None,
      metadata: Some({accountCreatedAt: ?None, declaredAge: ?None, birthdate: None}),
      otherRequiredDataStatus: #pending,
      deviceSignals: None,
    }: Server.context
  ),
)

let useAgeAssuranceServerDataContext = () => React.useContext(ageAssuranceServerDataContext)

module ContextProvider = {
  let make = React.Context.provider(ageAssuranceServerDataContext)
}

@react.component
let make = (~children) => {
  let {data: config} = useConfigQuery()
  let server = useServerStateQuery()
  let (state, metadata) = switch server.data->Option.flatMap(Null.toOption) {
  | Some(data) => (
      Boundary.optionalServerState(data)->Nullable.toOption,
      Nullable.toOption(data.metadata),
    )
  | None => (None, None)
  }
  let {data, errorUpdatedAt, status} = useOtherRequiredDataQuery()
  // The account error screen stays mounted during a data-less retry.
  let otherRequiredDataStatus = switch data {
  | Some(_) => #success
  | None if status === #error || errorUpdatedAt > 0.0 => #error
  | None => #pending
  }
  let {data: deviceSignals} = useDeviceSignalsQuery()
  let value = React.useMemo6(() => {
    let birthdate = data->Option.flatMap(data => JsValue.isTruthy(data) ? data.birthdate : None)
    let declaredAge =
      birthdate->Option.flatMap(value =>
        value === "" ? None : Some(Boundary.getAge(Date.fromString(value)))
      )

    (
      {
        config,
        state,
        metadata: Some({
          accountCreatedAt: ?(metadata->Option.flatMap(value => value.accountCreatedAt)),
          ?declaredAge,
          birthdate,
        }),
        otherRequiredDataStatus,
        deviceSignals,
      }: Server.context
    )
  }, (config, state, data, metadata, otherRequiredDataStatus, deviceSignals))
  <ContextProvider value>{children}</ContextProvider>
}

let \"AgeAssuranceServerDataProvider" = make
