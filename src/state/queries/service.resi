type describeServer = RescriptAtproto.Server.describeServer
let \"RQKEY": string => array<string>
let useServiceQuery: string => ReactQuery.fullQueryResult<describeServer>

@module("#/lexicons") @scope(("com", "atproto", "server"))
external requestPasswordReset: RescriptAtproto.Client.method<
  RescriptAtproto.Server.requestPasswordResetInput,
  unit,
> = "requestPasswordReset"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external resetPassword: RescriptAtproto.Client.method<
  RescriptAtproto.Server.resetPasswordInput,
  unit,
> = "resetPassword"
