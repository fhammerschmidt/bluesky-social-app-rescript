type client
type payload
type experiment
type rule = {id?: string, condition?: JSON.t}
type definition = {rules?: array<rule>}
@unboxed type groupMember = Text(string) | Number(float)
type savedGroups = dict<array<groupMember>>
type options = {apiHost: string, clientKey: string, enableDevMode?: bool, savedGroups?: savedGroups}
type refreshOptions = {timeout?: float, skipCache?: bool}
type initOptions = {timeout?: float}
type initResult = {success: bool, source: string, error?: JsError.t}
type syncOptions = {payload: payload}
type featureResult = {on: bool, ruleId?: string, value: unknown}
@module("@growthbook/growthbook") @new external make: options => client = "GrowthBook"
@send external getPayload: client => payload = "getPayload"
@send external getDecryptedPayload: client => payload = "getDecryptedPayload"
@send external getFeatures: client => dict<definition> = "getFeatures"
@send external initSync: (client, syncOptions) => client = "initSync"
@send external init: (client, initOptions) => promise<initResult> = "init"
@send external refreshFeatures: (client, refreshOptions) => promise<unit> = "refreshFeatures"
@send external setPayload: (client, payload) => promise<unit> = "setPayload"
@send external setAttributes: (client, 'attrs) => promise<unit> = "setAttributes"
@send external evalFeature: (client, string) => featureResult = "evalFeature"
@send external isOn: (client, string) => bool = "isOn"
@get external dateUpdated: payload => Nullable.t<string> = "dateUpdated"
@get external savedGroups: payload => Nullable.t<savedGroups> = "savedGroups"
@get external experiments: payload => Nullable.t<array<experiment>> = "experiments"
type localStorage = {getItem: string => Null.t<string>, setItem: (string, string) => unit}
type polyfills = {localStorage: localStorage}
@module("@growthbook/growthbook") external setPolyfills: polyfills => unit = "setPolyfills"
type evaluationExperiment = {key: string}
type evaluationResult = {key: string, hashAttribute: string, hashValue: string}

type usage = {
  value: unknown,
  experiment?: evaluationExperiment,
  experimentResult?: evaluationResult,
}

@send
external setTrackingCallback: (client, (evaluationExperiment, evaluationResult) => unit) => unit =
  "setTrackingCallback"

@send
external setFeatureUsageCallback: (client, (string, usage) => unit) => unit =
  "setFeatureUsageCallback"

@send external getFeatureValue: (client, string, 'a) => 'a = "getFeatureValue"
