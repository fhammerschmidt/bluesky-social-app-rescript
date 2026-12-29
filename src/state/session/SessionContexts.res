module Client = RescriptAtproto.Client

let stateContext = React.createContext(
  ({accounts: [], currentAccount: None, hasSession: false}: SessionAccount.session),
)

ReactElements.setContextDisplayName(stateContext, "SessionStateContext")

// A bundle exists for logged-out users too; only absence of a provider is null.
let bundleContext = React.createContext((Null.null: Null.t<SessionCore.bundleView>))
ReactElements.setContextDisplayName(bundleContext, "SessionBundleContext")

// This check reads the live store rather than the render snapshot.
let isCurrentSessionClientContext = React.createContext((_: Client.t) => false)
ReactElements.setContextDisplayName(isCurrentSessionClientContext, "IsCurrentSessionClientContext")

let apiContext = React.createContext(
  (
    {
      createAccount: async (_, _) => (),
      login: async (_, _) => (),
      logoutCurrentAccount: _ => (),
      logoutEveryAccount: _ => (),
      resumeSession: async (_, _) => (),
      removeAccount: _ => (),
      partialRefreshSession: async () => (),
      refreshSession: () => Promise.resolve(None),
    }: SessionContextTypes.api
  ),
)

ReactElements.setContextDisplayName(apiContext, "SessionApiContext")

let useOneTaskAtATime = () => {
  let abortController = React.useRef(None)
  React.useCallback0(() => {
    abortController.current->Option.forEach(Abort.abort)
    let controller = Abort.make()
    abortController.current = Some(controller)
    Abort.signal(controller)
  })
}

let useSession = () => React.useContext(stateContext)
let useSessionApi = () => React.useContext(apiContext)
let useIsCurrentSessionClient = () => React.useContext(isCurrentSessionClientContext)

type dialogs = {signinDialogControl: BadgeUi.dialogControl}

@module("#/components/dialogs/GlobalDialogControls")
external useGlobalDialogsControlContext: unit => dialogs = "useGlobalDialogsControlContext"

let useRequireAuth = () => {
  let {hasSession} = useSession()
  let closeAll = SettingsRootUi.useCloseAllActiveElements()
  let {signinDialogControl} = useGlobalDialogsControlContext()
  React.useCallback3(fn => {
    if hasSession {
      fn()->ignore
    } else {
      closeAll()
      BadgeUi.openDialog(signinDialogControl)
    }
  }, (hasSession, signinDialogControl, closeAll))
}

// A public bundle serves unauthenticated appview requests; a missing provider
// is an invariant failure. Each hook reports its own name.
let useBundle = hook =>
  switch React.useContext(bundleContext) {
  | Null.Value(bundle) => bundle
  | Null => JsExn.throw(JsError.make(`${hook}() must be below <SessionProvider>.`))
  }

let useAppviewClient = () => useBundle("useAppviewClient").appviewClient
let usePdsClient = () => useBundle("usePdsClient").pdsClient
let useChatClient = () => useBundle("useChatClient").chatClient
let useFirstPartyProxyClient = () => useBundle("useFirstPartyProxyClient").firstPartyProxyClient
let useThirdPartyProxyClient = () => useBundle("useThirdPartyProxyClient").thirdPartyProxyClient

@module("#/lib/constants")
external isBlueskyModerationService: string => bool = "isBlueskyModerationService"

let useLabelerProxyClient = labelerDid => {
  let firstParty = useFirstPartyProxyClient()
  let thirdParty = useThirdPartyProxyClient()
  switch labelerDid {
  | Some(did) if did !== "" && isBlueskyModerationService(did) => firstParty
  | _ => thirdParty
  }
}

let useMaybePdsClient = () =>
  switch React.useContext(bundleContext) {
  | Null.Value({session: Nullable.Value(_), pdsClient}) => Null.make(pdsClient)
  | _ => Null.null
  }

let useMaybeChatClient = () =>
  switch React.useContext(bundleContext) {
  | Null.Value({session: Nullable.Value(_), chatClient}) => Null.make(chatClient)
  | _ => Null.null
  }

let usePublicAppviewClient = () => SessionClients.getPublicAppviewClient()
