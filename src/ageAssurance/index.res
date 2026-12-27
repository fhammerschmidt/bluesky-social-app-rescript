module Types = AgeAssuranceTypes

let logger = AgeAssuranceLogger.logger
let prefetchAgeAssuranceConfig = Data.prefetchConfig
let prefetchAgeAssuranceServerData = Data.prefetchAgeAssuranceServerData
let refetchAgeAssuranceServerState = Data.refetchServerState
let usePatchAgeAssuranceOtherRequiredData = Data.usePatchOtherRequiredData
let usePatchAgeAssuranceServerState = Data.usePatchServerState

type context = {
  @as("Access") accessValues: Types.accessValues,
  @as("Status") statusValues: Types.statusValues,
  state: Types.state,
  flags: Types.flags,
}

let ageAssuranceStateContext = React.createContext({
  accessValues: Types.\"AgeAssuranceAccess",
  statusValues: Types.\"AgeAssuranceStatus",
  state: {
    lastInitiatedAt: ?None,
    status: Types.\"AgeAssuranceStatus".unknown,
    access: Types.\"AgeAssuranceAccess".full,
  },
  flags: {
    isAgeRestricted: false,
    adultContentDisabled: false,
    chatDisabled: false,
    groupChatDisabled: false,
    hasDeclaredAge: false,
    isDeclaredUnderAdultAge: false,
    isOverRegionMinAccessAge: false,
    isOverAppMinAccessAge: false,
    allowsDeviceVerification: false,
    hasSharedDeviceSignals: false,
  },
})

// The public hook is the preferred entry point over the lower-level server data.
let useAgeAssurance = () => React.useContext(ageAssuranceStateContext)

module StateProvider = {
  let make = React.Context.provider(ageAssuranceStateContext)
}

type pushTokenInput = {isAgeRestricted: bool}

@module("#/lib/notifications/notifications")
external useGetAndRegisterPushToken: unit => pushTokenInput => promise<
  option<ExpoNotifications.devicePushToken>,
> = "useGetAndRegisterPushToken"

module InnerProvider = {
  @react.component
  let make = (~children) => {
    let state = AgeAssuranceState.useAgeAssuranceState()
    let {metadata, deviceSignals} = Data.useAgeAssuranceServerDataContext()
    let regionConfig = AgeAssuranceUtil.useAgeAssuranceRegionConfigWithFallback()
    let getAndRegisterPushToken = useGetAndRegisterPushToken()
    let handleAccessUpdate = React.useCallback4(state => {
      let flags = AgeAssuranceUtil.computeAgeAssuranceFlags({
        state,
        regionConfig,
        ?metadata,
        ?deviceSignals,
      })
      if flags.isAgeRestricted {
        getAndRegisterPushToken({isAgeRestricted: true})->ignore
      }
    }, (getAndRegisterPushToken, regionConfig, metadata, deviceSignals))
    AgeAssuranceState.useOnAgeAssuranceAccessUpdate(handleAccessUpdate)
    let value = React.useMemo4(() => {
      let result = {
        accessValues: Types.\"AgeAssuranceAccess",
        statusValues: Types.\"AgeAssuranceStatus",
        state,
        flags: AgeAssuranceUtil.computeAgeAssuranceFlags({
          state,
          regionConfig,
          ?metadata,
          ?deviceSignals,
        }),
      }
      AgeAssuranceLogger.debug(logger, "useAgeAssurance", result)->ignore
      result
    }, (state, metadata, regionConfig, deviceSignals))
    <StateProvider value>{children}</StateProvider>
  }
}

@react.component
let make = (~children) =>
  <Data>
    <InnerProvider>
      <RedirectOverlay.OverlayProvider>{children}</RedirectOverlay.OverlayProvider>
    </InnerProvider>
  </Data>

let \"Provider" = make
