module Client = RescriptAtproto.Client
type describeServer = {availableUserDomains: array<string>}
@module("#/lib/lexClient") external createServiceClient: string => Client.t = "createServiceClient"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external describeServer: Client.method<unit, describeServer> = "describeServer"

let \"RQKEY" = serviceUrl => ["service", serviceUrl]

let isValidUrl = url =>
  Bindings.NativeControl.tryCatchSync(
    () => {
      Bindings.Url.make(url)->ignore
      true
    },
    _ => false,
  )

let useServiceQuery = serviceUrl =>
  Bindings.ReactQuery.useEnabledQuery({
    queryKey: \"RQKEY"(serviceUrl),
    queryFn: async () =>
      await Client.callWithoutParams(createServiceClient(serviceUrl), describeServer),
    enabled: isValidUrl(serviceUrl),
  })
