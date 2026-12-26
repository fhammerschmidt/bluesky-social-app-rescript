module Types = AgeAssuranceTypes
module Region = RescriptAtproto.AgeAssurance
module Server = AgeAssuranceServerDataUi

type computeInput = {
  hasSession: bool,
  geolocation: GeolocationTypes.t,
  config?: Region.config,
  state?: Region.serverState,
  metadata?: Types.metadata,
  otherRequiredDataStatus: Server.otherRequiredDataStatus,
  deviceSignals?: ExpoAgeRange.response,
}

type computed = {state: Types.state, flags?: Types.flags}

type computeLog = {
  region: Region.region,
  state: option<Region.serverState>,
  metadata: option<Types.metadata>,
  computed: Types.state,
}

type stateLog = {state: Types.state}

let defaultState = (): Types.state => {
  status: Types.\"AgeAssuranceStatus".unknown,
  access: Types.\"AgeAssuranceAccess".safe,
}

let computeFromAccountData = (input: computeInput, region): Types.state => {
  let metadata = input.metadata
  let deviceSignals = input.deviceSignals
  let {?assuredAge} = AgeAssuranceUtil.getAgeAssuranceDataFromDeviceSignals(
    region,
    deviceSignals->Nullable.fromOption,
  )
  let result = BskyAgeAssurance.computeRegionAccess(
    region,
    {
      accountCreatedAt: AgeAssuranceUtil.accountCreatedAt(metadata->Nullable.fromOption),
      declaredAge: AgeAssuranceUtil.declaredAge(metadata->Nullable.fromOption),
      ?assuredAge,
    },
  )
  let state = input.state->Nullable.fromOption->Nullable.toOption
  let lastInitiatedAt = state->Option.flatMap(state => state.lastInitiatedAt)
  let status = switch state {
  | Some({status}) if JsValue.isTruthy(status) => Types.parseStatusFromString(status)
  | _ => Types.\"AgeAssuranceStatus".unknown
  }
  let access = if JsValue.isTruthy(result) {
    Types.parseAccessFromString(Nullable.getUnsafe(result).access)
  } else {
    Types.\"AgeAssuranceAccess".full
  }
  let computed = {?Types.lastInitiatedAt, status, access}
  AgeAssuranceLogger.debug(
    AgeAssuranceLogger.logger,
    "computeAgeAssuranceState",
    {
      region,
      state: input.state,
      metadata,
      computed,
    },
  )->ignore
  computed
}

/** Evaluate the current state from the existing server state, region config
    and account/device data. The server's terminal state retains precedence. */
let computeAgeAssuranceState = (input: computeInput): Types.state =>
  if !input.hasSession {
    defaultState()
  } else {
    switch input.config->Nullable.fromOption->Nullable.toOption {
    | None =>
      AgeAssuranceLogger.warn(
        AgeAssuranceLogger.logger,
        "useAgeAssuranceState: missing config",
      )->ignore
      {
        status: Types.\"AgeAssuranceStatus".unknown,
        access: Types.\"AgeAssuranceAccess".safe,
        error: #config,
      }
    | Some(config) =>
      let region = AgeAssuranceUtil.getAgeAssuranceRegionConfigWithFallback(
        config,
        input.geolocation,
      )
      switch (
        region.countryCode !== "*",
        input.state->Nullable.fromOption->Nullable.toOption,
        input.otherRequiredDataStatus,
      ) {
      | (true, Some({status: "assured" | "blocked"} as state), _) => {
          lastInitiatedAt: ?state.lastInitiatedAt,
          status: Types.parseStatusFromString(state.status),
          access: Types.parseAccessFromString(state.access),
        }
      | (_, _, #error) => {
          status: Types.\"AgeAssuranceStatus".unknown,
          access: Types.\"AgeAssuranceAccess".none,
          error: #"account-data",
        }
      | _ => computeFromAccountData(input, region)
      }
    }
  }

@get external serverAccountCreatedAt: Region.stateMetadata => option<string> = "accountCreatedAt"
type storage
@module("#/storage") external device: storage = "device"
@send external readGeolocation: (storage, array<string>) => Nullable.t<GeolocationTypes.t> = "get"
@module("#/lib/strings/time") external getAge: Date.t => float = "getAge"

/** Last-ditch, out-of-band cached state read (e.g. during account creation). */
let unsafeGetAndComputeAgeAssurance = ({did}: Server.didInput): computed => {
  let config = Server.getConfigFromCache()
  let state = Server.getServerStateFromCache({did: did})
  let requiredData = Server.getOtherRequiredDataFromCache({did: did})
  let geolocation = device->readGeolocation(["mergedGeolocation"])
  switch (config, state, requiredData, geolocation) {
  | (
      Nullable.Value(config),
      Nullable.Value(state),
      Nullable.Value(requiredData),
      Nullable.Value(geolocation),
    ) =>
    let region = AgeAssuranceUtil.getAgeAssuranceRegionConfigWithFallback(config, geolocation)
    // Device signals are scoped to a matched region, never the fallback.
    let deviceRegion = AgeAssuranceUtil.getAgeAssuranceRegionConfigForGeolocation(
      config,
      geolocation,
    )
    let deviceSignals = switch deviceRegion {
    | Nullable.Value(region) => Server.getDeviceSignalsFromCacheForRegion({did, region})
    | _ => Nullable.undefined
    }
    let accountCreatedAt = switch state.metadata {
    | Nullable.Value(metadata) => serverAccountCreatedAt(metadata)
    | _ => None
    }
    let birthdate = requiredData.birthdate
    let declaredAge = if JsValue.isTruthy(birthdate) {
      Some(getAge(Date.fromString(birthdate->Option.getOr(""))))
    } else {
      None
    }
    let metadata: Types.metadata = {?accountCreatedAt, ?declaredAge, birthdate}
    let deviceSignals = deviceSignals->Nullable.toOption
    let computed = computeAgeAssuranceState({
      hasSession: true,
      config,
      geolocation,
      state: state.state,
      metadata,
      otherRequiredDataStatus: #success,
      ?deviceSignals,
    })
    {
      state: computed,
      flags: AgeAssuranceUtil.computeAgeAssuranceFlags({
        state: computed,
        regionConfig: region,
        metadata,
        ?deviceSignals,
      }),
    }
  | _ => {state: defaultState()}
  }
}

type session = {hasSession: bool}
@module("#/state/session") external useSession: unit => session = "useSession"
@module("#/geolocation") external useGeolocation: unit => GeolocationTypes.t = "useGeolocation"

let useAgeAssuranceState = () => {
  let {hasSession} = useSession()
  let geolocation = useGeolocation()
  let {config, state, metadata, otherRequiredDataStatus, deviceSignals} = Server.useContext()
  React.useMemo7(() =>
    computeAgeAssuranceState({
      hasSession,
      geolocation,
      ?config,
      ?state,
      ?metadata,
      otherRequiredDataStatus,
      ?deviceSignals,
    })
  , (hasSession, geolocation, config, state, metadata, otherRequiredDataStatus, deviceSignals))
}

let useOnAgeAssuranceAccessUpdate = cb => {
  let state = useAgeAssuranceState()
  // Start with null to emit the initial state.
  let (prevAccess, setPrevAccess) = ReactState.useNullVariantState(Null.null)
  React.useEffect3(() => {
    if prevAccess !== Null.make(state.access) {
      setPrevAccess(Null.make(state.access))
      cb(state)
      AgeAssuranceLogger.debug(
        AgeAssuranceLogger.logger,
        "useOnAgeAssuranceAccessUpdate",
        {state: state},
      )->ignore
    }
    None
  }, (cb, state, prevAccess))
}
