module Types = AgeAssuranceTypes

let logger = AgeAssuranceLogger.logger
let prefetchAgeAssuranceConfig = Data.prefetchConfig
let prefetchAgeAssuranceServerData = Data.prefetchAgeAssuranceServerData
let refetchAgeAssuranceServerState = Data.refetchServerState
let usePatchAgeAssuranceOtherRequiredData = Data.usePatchOtherRequiredData
let usePatchAgeAssuranceServerState = Data.usePatchServerState

type context = AgeAssuranceContext.context
let useAgeAssurance = AgeAssuranceContext.useAgeAssurance

module InnerProvider = {
  @react.component
  let make = (~children) => {
    let state = AgeAssuranceState.useAgeAssuranceState()
    let {metadata, deviceSignals} = Data.useAgeAssuranceServerDataContext()
    let regionConfig = AgeAssuranceUtil.useAgeAssuranceRegionConfigWithFallback()
    let getAndRegisterPushToken = Notifications.useGetAndRegisterPushToken()
    let handleAccessUpdate = React.useCallback4(state => {
      let flags = AgeAssuranceUtil.computeAgeAssuranceFlags({
        state,
        regionConfig,
        ?metadata,
        ?deviceSignals,
      })
      if flags.isAgeRestricted {
        getAndRegisterPushToken(Some({isAgeRestricted: true}))->ignore
      }
    }, (getAndRegisterPushToken, regionConfig, metadata, deviceSignals))
    AgeAssuranceState.useOnAgeAssuranceAccessUpdate(handleAccessUpdate)
    let value = React.useMemo4(() => {
      let result: context = {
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
    <AgeAssuranceContext.StateProvider value>{children}</AgeAssuranceContext.StateProvider>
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
