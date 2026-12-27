module Client = RescriptAtproto.Client
type describeServer = RescriptAtproto.Server.describeServer
@module("#/lib/lexClient") external createServiceClient: string => Client.t = "createServiceClient"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external describeServer: Client.method<unit, describeServer> = "describeServer"

let \"RQKEY" = serviceUrl => ["service", serviceUrl]

let isValidUrl = url =>
  try {
    Url.make(url)->ignore
    true
  } catch {
  | _ => false
  }

let useServiceQuery = serviceUrl =>
  ReactQuery.useEnabledQuery({
    queryKey: \"RQKEY"(serviceUrl),
    queryFn: async () =>
      await Client.callWithoutParams(createServiceClient(serviceUrl), describeServer),
    enabled: isValidUrl(serviceUrl),
  })

@module("#/lexicons") @scope(("com", "atproto", "server"))
external requestPasswordReset: Client.method<
  RescriptAtproto.Server.requestPasswordResetInput,
  unit,
> = "requestPasswordReset"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external resetPassword: Client.method<RescriptAtproto.Server.resetPasswordInput, unit> =
  "resetPassword"
