type context = {
  @as("Access") accessValues: AgeAssuranceTypes.accessValues,
  @as("Status") statusValues: AgeAssuranceTypes.statusValues,
  state: AgeAssuranceTypes.state,
  flags: AgeAssuranceTypes.flags,
}

let logger: AgeAssuranceLogger.t
let prefetchAgeAssuranceConfig: unit => unit
let prefetchAgeAssuranceServerData: Data.prefetchInput => promise<array<JsPromise.settlement<unit>>>

let refetchAgeAssuranceServerState: Data.clientInput => promise<
  Nullable.t<AgeAssuranceServerDataUi.serverData>,
>

let usePatchAgeAssuranceOtherRequiredData: unit => Data.requiredData => unit
let usePatchAgeAssuranceServerState: unit => RescriptAtproto.AgeAssurance.serverState => unit
let useAgeAssurance: unit => context
@react.component let make: (~children: React.element) => React.element
let \"Provider": React.component<props<React.element>>
