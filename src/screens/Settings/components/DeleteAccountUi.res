module Style = NativeStyle
module Client = RescriptAtproto.Client

@module("#/lexicons") @scope(("com", "atproto", "server"))
external requestDelete: Client.method<unit, unknown> = "requestAccountDelete"

@module("#/lexicons") @scope(("chat", "bsky", "actor"))
external chatDelete: Client.method<unit, unknown> = "deleteAccount"

type deletion = {did: string, password: string, token: string}

@module("#/lexicons") @scope(("com", "atproto", "server"))
external deleteAccount: Client.method<deletion, unit> = "deleteAccount"

type sessionApi = {removeAccount: BadgeUi.account => unit}
@module("#/state/session") external useSessionApi: unit => sessionApi = "useSessionApi"
@get @return(nullable) external handle: BadgeUi.account => option<string> = "handle"

type logInfo = {message: string}
@module("#/logger") @scope("logger") external logError: (unknown, logInfo) => unit = "error"
@module("#/Navigation") external resetToTab: [#Home] => unit = "resetToTab"

module Span = {
  type props = {style: Style.t, children?: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Span"
}

module Loader = {
  type props = {size: [#xs]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

@module("#/components/dialogs/EmailDialog/components/TokenField")
external isValidCode: string => bool = "isValidCode"

@module("#/components/Link")
external staticLink: React.component<dict<unknown>> = "SimpleInlineLinkText"

// Original any-valued error fallback is forwarded to React unchanged.
external rawErrorNode: unknown => React.element = "%identity"
