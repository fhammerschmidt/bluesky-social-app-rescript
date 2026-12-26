type computeInput = {
  hasSession: bool,
  geolocation: GeolocationTypes.t,
  config?: RescriptAtproto.AgeAssurance.config,
  state?: RescriptAtproto.AgeAssurance.serverState,
  metadata?: AgeAssuranceTypes.metadata,
  otherRequiredDataStatus: AgeAssuranceServerDataUi.otherRequiredDataStatus,
  deviceSignals?: ExpoAgeRange.response,
}

type computed = {state: AgeAssuranceTypes.state, flags?: AgeAssuranceTypes.flags}
let computeAgeAssuranceState: computeInput => AgeAssuranceTypes.state
let unsafeGetAndComputeAgeAssurance: AgeAssuranceServerDataUi.didInput => computed
let useAgeAssuranceState: unit => AgeAssuranceTypes.state
let useOnAgeAssuranceAccessUpdate: (AgeAssuranceTypes.state => unit) => unit
