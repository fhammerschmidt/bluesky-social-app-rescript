module Client = RescriptAtproto.Client
module Age = RescriptAtproto.AgeAssurance
module Server = AgeAssuranceServerDataUi

type requiredData = {birthdate: option<string>, actorDeclaration?: ActorDeclaration.declaration}
type clientInput = {appviewClient: Client.t}
type accountInput = {accountClient: Client.t}

@module("#/lib/persisted-query-storage")
external createStorage: string => ReactQueryPersistence.storage = "createPersistedQueryStorage"

@module("#/state/session/clients")
external publicAppviewClient: unit => Client.t = "getPublicAppviewClient"

@module("#/lexicons") @scope(("app", "bsky", "ageassurance"))
external configMethod: Client.method<unit, Age.config> = "getConfig"

@module("#/lexicons") @scope(("app", "bsky", "ageassurance"))
external stateMethod: Client.method<Age.regionKey, Nullable.t<Server.serverData>> = "getState"

@module("#/ageAssurance/debug") external debugEnabled: bool = "enabled"
@module("#/ageAssurance/debug") external debugConfig: Age.config = "config"
@module("#/ageAssurance/debug") external debugServerState: option<Server.serverData> = "serverState"
@module("#/ageAssurance/debug") external debugOtherRequiredData: requiredData = "otherRequiredData"

@module("#/ageAssurance/debug")
external useMockDeviceSignals: bool = "useMockDeviceSignalsAPIResponse"

@module("#/ageAssurance/debug")
external debugDeviceSignals: option<ExpoAgeRange.response> = "deviceSignals"

@module("#/ageAssurance/debug") external debugResolve: 'data => promise<'data> = "resolve"

@module("#/lib/async/retry")
external networkRetry: (float, unit => promise<'data>) => promise<'data> = "networkRetry"

@module("#/lib/async/retry")
external isRetryableRequestError: JsPromise.reason => bool = "isRetryableRequestError"

@module("#/storage") @scope("device")
external getGeolocation: array<string> => Nullable.t<GeolocationTypes.t> = "get"

@module("#/geolocation") external useGeolocation: unit => GeolocationTypes.t = "useGeolocation"

@module("#/state/birthdate")
external hasSnoozedBirthdate: Nullable.t<string> => bool = "hasSnoozedBirthdateUpdateForDid"

@module("#/state/birthdate")
external snoozeBirthdate: Nullable.t<string> => unit = "snoozeBirthdateUpdateAllowedForDid"

@module("#/lib/strings/time") external getAge: Date.t => float = "getAge"

@module("#/env") external isDev: bool = "IS_DEV"

@set
external setAccountCreatedAt: (Nullable.t<Age.stateMetadata>, option<string>) => unit =
  "accountCreatedAt"

// Undefined means no cached data; an actual cached null is a successful query value.
external cacheStateAsOptionalNull: Nullable.t<Server.serverData> => option<
  Null.t<Server.serverData>,
> = "%identity"

// Keep unknown enumerable SDK/cache fields and the actual native/web spread semantics.
external serverDataFromFields: dict<unknown> => Server.serverData = "%identity"
external declarationFromFields: dict<unknown> => ActorDeclaration.declaration = "%identity"
external requiredDataFromFields: dict<unknown> => requiredData = "%identity"

let copyWithOverride = (target, source, override) => {
  if AppEnv.isNative {
    JsObject.assignTwo(target, source, override)
  } else {
    JsObject.copyOwnEnumerableTo(target, source)
    JsObject.copyOwnEnumerableTo(target, override)
    target
  }
}

let mergeServerState = (prev, next) =>
  copyWithOverride(
    dict{"metadata": JsValue.toUnknown(dict{})},
    prev,
    dict{"state": JsValue.toUnknown(next)},
  )->serverDataFromFields

let mergeActorDeclaration = (prev: option<requiredData>, next) => {
  let previous = prev->Option.flatMap(data => JsValue.isTruthy(data) ? data.actorDeclaration : None)
  let declaration = copyWithOverride(dict{}, previous, next)->declarationFromFields
  {
    birthdate: prev->Option.flatMap(data => JsValue.isTruthy(data) ? data.birthdate : None),
    actorDeclaration: declaration,
  }
}

let mergeOtherRequiredData = (prev, next) =>
  copyWithOverride(dict{}, prev, next)->requiredDataFromFields

let mergeDeviceSignals = (prev, key, signals) => {
  let override = dict{}
  Dict.set(override, key, signals)
  copyWithOverride(dict{}, prev, override)
}

@get external optionalServerState: Server.serverData => Nullable.t<Age.serverState> = "state"
