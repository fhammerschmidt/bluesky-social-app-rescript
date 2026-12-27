type otherRequiredDataStatus = [#pending | #error | #success]

type context = {
  config: option<RescriptAtproto.AgeAssurance.config>,
  state: option<RescriptAtproto.AgeAssurance.serverState>,
  metadata: option<AgeAssuranceTypes.metadata>,
  otherRequiredDataStatus: otherRequiredDataStatus,
  deviceSignals: option<ExpoAgeRange.response>,
}

@module("#/ageAssurance/data")
external useContext: unit => context = "useAgeAssuranceServerDataContext"

type didInput = {did: string}
type regionInput = {did: string, region: RescriptAtproto.AgeAssurance.region}

type serverData = {
  state: RescriptAtproto.AgeAssurance.serverState,
  metadata: Nullable.t<RescriptAtproto.AgeAssurance.stateMetadata>,
}

type requiredData = {birthdate: option<string>}

@module("#/ageAssurance/data")
external getConfigFromCache: unit => Nullable.t<RescriptAtproto.AgeAssurance.config> =
  "getConfigFromCache"

@module("#/ageAssurance/data")
external getServerStateFromCache: didInput => Nullable.t<serverData> = "getServerStateFromCache"

@module("#/ageAssurance/data")
external getOtherRequiredDataFromCache: didInput => Nullable.t<requiredData> =
  "getOtherRequiredDataFromCache"

@module("#/ageAssurance/data")
external getDeviceSignalsFromCacheForRegion: regionInput => Nullable.t<ExpoAgeRange.response> =
  "getDeviceSignalsFromCacheForRegion"

@module("#/ageAssurance/data")
external getDeviceSignals: unit => promise<option<ExpoAgeRange.response>> = "getDeviceSignals"

type regionSignals = {
  did: string,
  region: RescriptAtproto.AgeAssurance.region,
  signals: ExpoAgeRange.response,
}

@module("#/ageAssurance/data")
external setDeviceSignalsForRegion: regionSignals => unit = "setDeviceSignalsForRegion"
