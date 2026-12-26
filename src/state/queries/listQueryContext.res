type account = {did: string}
type session = {currentAccount: Nullable.t<account>}
@module("#/state/session") external useSession: unit => session = "useSession"

@module("#/state/session")
external useAppviewClient: unit => RescriptAtproto.Client.t = "useAppviewClient"

@module("#/state/session") external usePdsClient: unit => RescriptAtproto.Client.t = "usePdsClient"
@module("#/state/queries") @scope(("STALE", "MINUTES")) external oneMinute: float = "ONE"

@module("#/state/preferences/moderation-opts")
external useModerationOpts: unit => Nullable.t<ProfileModeration.options> = "useModerationOpts"

@get external accountHandle: account => string = "handle"

@get external sessionHasSession: session => bool = "hasSession"
