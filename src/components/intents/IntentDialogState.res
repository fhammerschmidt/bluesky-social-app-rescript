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

type prefetchArgs = JoinLinks.keyArgs

let usePrefetchJoinLinkPreviews = JoinLinks.usePrefetchJoinLinkPreviews

let prefetchBeforeOpen = (prefetch: prefetchArgs => promise<unit>, code, openDialog) => {
  let pending = prefetch({JoinLinks.codes: [code], hasSession: true})
  JsPromise.race([pending, Timeout.timeout(200.0)])->JsPromise.finallyDo(openDialog)->ignore
}
