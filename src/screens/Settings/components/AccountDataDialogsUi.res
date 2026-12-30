module Style = NativeStyle
module Client = RescriptAtproto.Client
@module("#/state/session") external usePdsClient: unit => Client.t = "usePdsClient"
@module("#/state/session") external useChatClient: unit => Client.t = "useChatClient"
type sessionApi = {logoutCurrentAccount: [#Deactivated] => unit}
@module("#/state/session") external useSessionApi: unit => sessionApi = "useSessionApi"
type empty = {}

@module("#/lexicons") @scope(("com", "atproto", "server"))
external deactivateAccount: Client.method<empty, unit> = "deactivateAccount"

type repoInput = {did: string}

@module("#/lexicons") @scope(("com", "atproto", "sync"))
external getRepo: Client.method<repoInput, Uint8Array.t> = "getRepo"

@module("#/lexicons") @scope(("chat", "bsky", "actor"))
external exportAccountData: Client.method<unit, Uint8Array.t> = "exportAccountData"

type logMessage = {message: string}
type logReason = {message: JsPromise.reason}

@module("#/logger") @scope("logger")
external logDeactivate: (JsPromise.reason, logMessage) => unit = "error"

@module("#/logger") @scope("logger") external logExport: (string, logReason) => unit = "error"
type toastError = {@as("type") kind: [#error]}
@module("#/components/Toast") external showError: (string, toastError) => unit = "show"
@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module DeactivateButton = {
  type props = {
    color: [#negative],
    size: [#large],
    label: string,
    onPress: unit => promise<unit>,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module LoadingIcon = {
  type props = {icon: TEMPLATE.icon, position?: [#right]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module ScrollableInner = {
  type props = {
    accessibilityDescribedBy: string,
    accessibilityLabelledBy: string,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

@module("#/lexicons") @scope(("com", "atproto", "server"))
external activateAccount: Client.method<unit, unit> = "activateAccount"

type takedownSubject = {@as("$type") kind: [#"com.atproto.admin.defs#repoRef"], did: string}
type takedownAppeal = {action: AccountActions.reference, subject: takedownSubject, reason: string}

@module("#/lexicons") @scope(("tools", "ozone", "inbox"))
external appealTakedown: Client.method<takedownAppeal, unknown> = "appealActionedSubject"
