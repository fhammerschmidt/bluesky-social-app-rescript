module Client = RescriptAtproto.Client
type liveConfig = {did: string, domains: array<string>}
type serviceConfig = {checkEmailConfirmed: bool, topicsEnabled: bool, liveNow: array<liveConfig>}

type rawConfig = {
  checkEmailConfirmed: Nullable.t<bool>,
  topicsEnabled: Nullable.t<bool>,
  liveNow: Nullable.t<array<liveConfig>>,
}

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getConfig: Client.method<unit, rawConfig> = "getConfig"

let toServiceConfig = (data: rawConfig): serviceConfig => {
  checkEmailConfirmed: Bindings.JsValue.isTruthy(data.checkEmailConfirmed),
  topicsEnabled: Bindings.JsValue.isTruthy(data.topicsEnabled),
  liveNow: data.liveNow->Nullable.toOption->Option.getOr([]),
}

let useServiceConfigQuery = () => {
  let client = ListQueryContext.useAppviewClient()
  Bindings.ReactQuery.useFocusStaleQuery({
    refetchOnWindowFocus: true,
    staleTime: HandleQueries.fiveMinutes,
    queryKey: ["service-config"],
    queryFn: async () =>
      try {
        let data = await Client.callWithoutParams(client, getConfig)
        toServiceConfig(data)
      } catch {
      | _ => {checkEmailConfirmed: false, topicsEnabled: false, liveNow: []}
      },
  })
}
