type intent = {code: string}

type t = {
  verifyEmailDialogControl: BadgeUi.dialogControl,
  verifyEmailState: option<intent>,
  setVerifyEmailState: option<intent> => unit,
  groupChatJoinDialogControl: BadgeUi.dialogControl,
  groupChatJoinState: option<intent>,
  setGroupChatJoinState: option<intent> => unit,
}

// Preserve the original deliberately empty unprovided context.
type empty = {}
@module("react") external createContext: empty => React.Context.t<t> = "createContext"
let context = createContext({})
ReactState.setContextDisplayName(context, "IntentDialogsContext")
let useIntentDialogs = () => React.useContext(context)

module Provider = {
  let make = React.Context.provider(context)
}

type prefetchArgs = {codes: array<string>, hasSession: bool}

@module("#/state/queries/join-links")
external usePrefetchJoinLinkPreviews: unit => prefetchArgs => promise<unit> =
  "usePrefetchJoinLinkPreviews"

let prefetchBeforeOpen = (prefetch, code, openDialog) => {
  let pending = prefetch({codes: [code], hasSession: true})
  JsPromise.race([pending, Timeout.timeout(200.0)])->JsPromise.finallyDo(openDialog)->ignore
}
