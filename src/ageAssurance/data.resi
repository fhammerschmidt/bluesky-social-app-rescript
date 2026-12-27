type didInput = {did: string}
type clientInput = AgeAssuranceDataBoundary.clientInput
type accountInput = AgeAssuranceDataBoundary.accountInput
type requiredData = AgeAssuranceDataBoundary.requiredData
type signalsMap = dict<ExpoAgeRange.response>
type createdAtInput = {did: string, createdAt: string}
type birthdateInput = {did: string, birthdate: string}
type declarationInput = {did: string, actorDeclaration: ActorDeclaration.declaration}
type regionInput = {did: string, region: RescriptAtproto.AgeAssurance.region}

type regionSignals = {
  did: string,
  region: RescriptAtproto.AgeAssurance.regionKey,
  signals: ExpoAgeRange.response,
}

type prefetchInput = {
  appviewClient: RescriptAtproto.Client.t,
  accountClient: RescriptAtproto.Client.t,
}

let setCreatedAtForDid: createdAtInput => unit
let setBirthdateForDid: birthdateInput => unit
let configQueryKey: array<string>
let getConfig: unit => promise<RescriptAtproto.AgeAssurance.config>
let getConfigFromCache: unit => option<RescriptAtproto.AgeAssurance.config>
let prefetchConfig: unit => unit
let refetchConfig: unit => promise<RescriptAtproto.AgeAssurance.config>

let useConfigQuery: unit => ReactQuery.Dedicated.customQueryResult<
  RescriptAtproto.AgeAssurance.config,
>

let createServerStateQueryKey: didInput => array<string>
let getServerState: clientInput => promise<Null.t<AgeAssuranceServerDataUi.serverData>>
let getServerStateFromCache: didInput => Nullable.t<AgeAssuranceServerDataUi.serverData>
let prefetchServerState: clientInput => promise<unit>
let refetchServerState: clientInput => promise<Nullable.t<AgeAssuranceServerDataUi.serverData>>
let usePatchServerState: unit => RescriptAtproto.AgeAssurance.serverState => unit

let useServerStateQuery: unit => ReactQuery.Dedicated.customQueryResult<
  Null.t<AgeAssuranceServerDataUi.serverData>,
>

let createOtherRequiredDataQueryKey: didInput => array<string>
let getOtherRequiredDataFromCache: didInput => option<requiredData>
let setOtherRequiredDataActorDeclarationCache: declarationInput => unit
let prefetchOtherRequiredData: accountInput => promise<unit>
let usePatchOtherRequiredData: unit => requiredData => unit
let useOtherRequiredDataQuery: unit => ReactQuery.Dedicated.customQueryResult<requiredData>
let createDeviceSignalsQueryKey: didInput => array<string>
let getDeviceSignals: unit => promise<option<ExpoAgeRange.response>>
let getDeviceSignalsMapFromCache: didInput => option<signalsMap>
let getDeviceSignalsFromCacheForRegion: regionInput => option<ExpoAgeRange.response>
let setDeviceSignalsForRegion: regionSignals => unit
let prefetchDeviceSignals: clientInput => promise<unit>
let useDeviceSignalsQuery: unit => ReactQuery.Dedicated.customQueryResult<ExpoAgeRange.response>
let prefetchAgeAssuranceServerData: prefetchInput => promise<array<JsPromise.settlement<unit>>>
let clearAgeAssuranceServerDataForDid: didInput => unit
let clearAgeAssuranceServerDataForAll: unit => unit
let useAgeAssuranceServerDataContext: unit => AgeAssuranceServerDataUi.context
@react.component let make: (~children: React.element) => React.element
let \"AgeAssuranceServerDataProvider": React.component<props<React.element>>
