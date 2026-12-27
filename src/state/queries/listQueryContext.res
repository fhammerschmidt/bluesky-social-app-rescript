type account = {did: string}
type session = {currentAccount: Nullable.t<account>}
@module("#/state/session") external useSession: unit => session = "useSession"

@module("#/state/session")
external useAppviewClient: unit => RescriptAtproto.Client.t = "useAppviewClient"

@module("#/state/session") external usePdsClient: unit => RescriptAtproto.Client.t = "usePdsClient"
@module("#/state/queries") @scope(("STALE", "MINUTES")) external oneMinute: float = "ONE"

@module("#/state/preferences/ModerationOptions")
external useModerationOpts: unit => Nullable.t<ProfileModeration.options> = "useModerationOpts"

@get external accountHandle: account => string = "handle"

@get external sessionHasSession: session => bool = "hasSession"

// The moderation hook returns undefined until its provider is ready.
@module("#/state/preferences/ModerationOptions")
external useModerationOptsOption: unit => option<ProfileModeration.options> = "useModerationOpts"

@module("#/state/session")
external useChatClient: unit => RescriptAtproto.Client.t = "useChatClient"

@module("#/state/queries/profile")
external profileKey: string => array<string> = "RQKEY"

type optionalProfileInput = {did: option<string>}
type optionalProfileQuery = {data: Nullable.t<ProfileModeration.view>}

@module("#/state/queries/profile")
external useOptionalProfileQuery: optionalProfileInput => optionalProfileQuery = "useProfileQuery"
