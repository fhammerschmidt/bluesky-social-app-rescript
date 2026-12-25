module Style = Bindings.NativeStyle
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
type cleanedError = {raw?: string, clean?: string}

@module("#/lib/hooks/useCleanError")
external useCleanError: unit => Bindings.JsPromise.reason => cleanedError = "useCleanError"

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

let rawMessage = (reason, result: cleanedError) =>
  switch result.raw {
  | Some(raw) if Bindings.JsValue.isTruthy(raw) => Bindings.JsValue.toUnknown(raw)
  | _ => Bindings.JsValue.toUnknown(reason)
  }

let cleanMessage = (reason, result: cleanedError) =>
  switch result.clean {
  | Some(clean) if Bindings.JsValue.isTruthy(clean) => Bindings.JsValue.toUnknown(clean)
  | _ => rawMessage(reason, result)
  }
