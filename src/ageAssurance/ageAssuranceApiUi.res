module Client = RescriptAtproto.Client
module Age = RescriptAtproto.AgeAssurance

@module("#/lib/constants") external devAppview: string = "DEV_ENV_APPVIEW"
@module("#/lib/constants") external publicAppview: string = "PUBLIC_APPVIEW"
@module("#/lib/constants") external publicAppviewDid: string = "PUBLIC_APPVIEW_DID"
@module("#/env") external proxyDid: string = "BLUESKY_PROXY_DID"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external serviceAuth: Client.method<Client.serviceAuthParams, Client.serviceAuthResult> =
  "getServiceAuth"

@module("#/lexicons") @scope(("app", "bsky", "ageassurance"))
external begin: Client.method<Age.beginParams, Age.serverState> = "begin"

type scopedAgent = {service: string, headers: dict<string>}
type scopedOptions = {includeDeviceSessionHeaders: bool, validateResponse: bool}

@module("#/lib/lexClient")
external createScopedClient: (scopedAgent, scopedOptions) => Client.t = "createLexClient"

@module("#/ageAssurance")
external usePatchState: unit => Age.serverState => unit = "usePatchAgeAssuranceServerState"

type beginMetric = {platform: string, countryCode: string, regionCode: option<string>}
@send external metricBegin: (PostUi.analytics, string, beginMetric) => unknown = "metric"

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external appeal: Client.method<Age.appealParams, unknown> = "appealActionedSubject"

@module("#/ageAssurance") external logger: AgeAssuranceLogger.t = "logger"

type errorMetric = {code: string}
@send external metricError: (PostUi.analytics, string, errorMetric) => unknown = "metric"

@module("#/lib/xrpc-error")
external matchXrpcError: (JsPromise.reason, Client.method<'a, 'b>) => option<string> =
  "matchXrpcError"
