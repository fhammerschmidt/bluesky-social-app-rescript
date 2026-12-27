module PasswordSession = RescriptAtproto.PasswordSession
module Client = RescriptAtproto.Client
@module("#/lib/constants") external publicService: string = "PUBLIC_BSKY_SERVICE"
type refreshOptions = {strategy: [#"prefer-low-latency" | #"prefer-fresh-gates"]}

@module("#/analytics") @scope("features")
external refreshGates: refreshOptions => promise<unit> = "refresh"

type clients<'session> = {
  session: 'session,
  appviewClient: Client.t,
  pdsClient: Client.t,
  chatClient: Client.t,
  firstPartyProxyClient: Client.t,
  thirdPartyProxyClient: Client.t,
}

type bundle<'session> = {...clients<'session>, service: Url.t}
type activeBundle = bundle<PasswordSession.t>
type publicBundle = bundle<Null.t<unit>>
type bundleView = bundle<Nullable.t<PasswordSession.t>>

type onSessionChange = (
  activeBundle,
  string,
  SessionReducerTypes.sessionEvent,
  option<PasswordSession.data>,
) => unit

type snapshot = {account: SessionAccount.t, bundle: activeBundle}

// A live bundle's service is a getter; never evaluate destroyed session data.
@val @scope("Object")
external addServiceGetter: (
  clients<PasswordSession.t>,
  @as("service") _,
  JsObject.getterDescriptor<Url.t>,
) => activeBundle = "defineProperty"

// Widen the existing raw bundle object without recreating it; all keys retain
// their identity. The actual compiler cannot width-coerce these record types.
external activeView: activeBundle => bundleView = "%identity"
external diagnosticKey: activeBundle => SessionDiagnostics.scopeIdentity = "%identity"

let bundleKillSwitches: WeakMap.t<activeBundle, unit => unit> = WeakMap.make()

let registerBundleKillSwitch = (bundle, kill) =>
  bundleKillSwitches->WeakMap.set(bundle, kill)->ignore

// A view has a nullable session; the actual native object identity is retained.
// Used only after the nullable session has been narrowed to a live value.
external activeFromView: bundleView => activeBundle = "%identity"

let disposeBundle = (bundle: bundleView) =>
  switch bundle.session {
  | Nullable.Value(session) if !PasswordSession.destroyed(session) =>
    bundleKillSwitches->WeakMap.get(activeFromView(bundle))->Option.forEach(kill => kill()->ignore)
  | _ => ()
  }

let disposeActive = bundle => disposeBundle(activeView(bundle))

let buildBundle = (session, storedPdsUrl) => {
  let agent = switch storedPdsUrl {
  | Some(url) if url !== "" && UrlHelpers.canParseUrl(Url.String(url), None) =>
    SessionClients.routeSessionToPds(session, url)
  | _ => PasswordSession.asAgent(session)
  }
  let fields: clients<PasswordSession.t> = {
    session,
    appviewClient: SessionClients.buildAppviewClient(agent),
    pdsClient: SessionClients.buildPdsClient(agent),
    chatClient: SessionClients.buildChatClient(agent),
    firstPartyProxyClient: SessionClients.buildFirstPartyProxyClient(agent),
    thirdPartyProxyClient: SessionClients.buildThirdPartyProxyClient(agent),
  }
  addServiceGetter(
    fields,
    {
      get: () =>
        Url.make(
          PasswordSession.destroyed(session)
            ? publicService
            : PasswordSession.data(session).service,
        ),
      enumerable: true,
      configurable: true,
    },
  )
}

@unboxed type loggedError = Error(JsError.t) | Text(string)
type context = {message: string}
@module("#/logger") @scope("logger") external logHookError: (loggedError, context) => unit = "error"

type hookInput = {
  onSessionChange: onSessionChange,
  getBundle: unit => activeBundle,
  getDid: unit => string,
}

type hooks = {
  ...PasswordSession.resumeOptions<Fetch.input, Fetch.init, Fetch.response>,
  arm: unit => unit,
  kill: unit => unit,
}

// Arming controls callbacks; killing additionally disables requests forever.
// Keep these independent, matching the original explicit arm/kill operations.
let makeSessionHooks = ({onSessionChange, getBundle, getDid}: hookInput): hooks => {
  let armed = ref(false)
  let killed = ref(false)
  let dispatch = (event, sessionData) =>
    if armed.contents {
      NativeControl.tryCatchSync(
        () => {
          let did = getDid()
          onSessionChange(getBundle(), did, event, sessionData)
          if event !== #update {
            SessionLogging.addSessionErrorLog(did, event)
          }
        },
        reason => {
          let error = switch reason {
          | JsPromise.Error(error) => Error(error)
          | _ => Text(JsPromise.stringify(reason))
          }
          logHookError(
            error,
            {message: `session: onSessionChange threw for a '${(event :> string)}' event`},
          )
        },
      )
    }
  let diagnostics = SessionDiagnostics.createSessionDiagnostics(SessionNetwork.networkAwareFetch)
  {
    fetch: (input, init) => {
      if killed.contents {
        JsExn.throw(JsError.make("session disposed"))
      }
      diagnostics.fetch(input, init)
    },
    onUpdated: data => dispatch(#update, Some(data)),
    onDeleted: data => {
      if !armed.contents && !killed.contents {
        SessionDiagnostics.reportSessionFailure(
          SessionDiagnostics.getIdentity(diagnostics),
          {phase: #initialization},
        )
      }
      dispatch(#expired, Some(data))
    },
    onUpdateFailure: (_, _) => dispatch(#"network-error", None),
    arm: () => {
      armed := true
      diagnostics.bind(diagnosticKey(getBundle()))
    },
    kill: () => {
      killed := true
      armed := false
    },
  }
}

let createPublicSessionBundle = (): publicBundle => {
  SessionModeration.configureModerationForGuest()
  {
    session: Null.null,
    appviewClient: SessionClients.getPublicAppviewClient(),
    pdsClient: SessionClients.getUnauthenticatedThrowingClient(),
    chatClient: SessionClients.getUnauthenticatedThrowingClient(),
    firstPartyProxyClient: SessionClients.getUnauthenticatedThrowingClient(),
    thirdPartyProxyClient: SessionClients.getUnauthenticatedThrowingClient(),
    service: Url.make(publicService),
  }
}

let finishPreparation = (bundle, preparation, snapshot) => {
  let finish = NativeControl.createPreparedAwaitRecovery(
    args => args,
    _ => None,
    (_, _) => (),
    ((_, preparation, _)) => preparation,
    ((bundle, _, snapshot), _) => {
      if PasswordSession.destroyed(bundle.session) {
        JsExn.throw(JsError.make("Session was revoked while it was being prepared"))
      }
      snapshot()
    },
    ((bundle, _, _), reason) => {
      disposeActive(bundle)
      JsExn.throw(reason)
    },
  )
  finish((bundle, preparation, snapshot))
}

// The bundle is assigned before arming. Earlier SDK hooks remain inert.
let deferredBundle = () => {
  let bundle = ref(None)
  let getBundle = () =>
    switch bundle.contents {
    | Some(bundle) => bundle
    | None => JsExn.throw(JsError.make("Session bundle not initialized"))
    }
  (bundle, getBundle)
}

let accountFromSession = (session, storedPdsUrl) => {
  let data = PasswordSession.data(session)
  SessionData.sessionDataToSessionAccount(Nullable.make(data), data.service, storedPdsUrl)
}

let sessionDataToSessionAccountOrThrow = session =>
  switch accountFromSession(session, None) {
  | Some(account) => account
  | None => JsExn.throw(JsError.make("Expected an active session"))
  }

let prefetchAge = (bundle: activeBundle) =>
  Data.prefetchAgeAssuranceServerData({
    appviewClient: bundle.appviewClient,
    accountClient: bundle.pdsClient,
  })

// The concrete hook record spreads the SDK fields and adds app-only arm/kill.
// The pinned compiler rejects record width coercion here; retain the raw object.
external asSdkHooks: hooks => PasswordSession.resumeOptions<
  Fetch.input,
  Fetch.init,
  Fetch.response,
> = "%identity"

// Preserve the actual bundle identity; the narrow consumer sees its two clients.
external moderationClients: activeBundle => SessionModeration.moderationSession = "%identity"

let createSessionBundleAndResume = async (storedAccount: SessionAccount.t, onSessionChange) => {
  let gates = refreshGates({strategy: #"prefer-low-latency"})
  let (deferred, getBundle) = deferredBundle()
  let hooks = makeSessionHooks({onSessionChange, getBundle, getDid: () => storedAccount.did})
  let sessionData = SessionData.sessionAccountToSessionData(storedAccount)
  let session = if SessionData.isSessionExpired(storedAccount) {
    await PasswordSession.resume(sessionData, asSdkHooks(hooks))
  } else {
    PasswordSession.make(sessionData, asSdkHooks(hooks))
  }
  let bundle = buildBundle(session, storedAccount.pdsUrl)
  deferred := Some(bundle)
  registerBundleKillSwitch(bundle, hooks.kill)
  let earlyAccount = accountFromSession(session, storedAccount.pdsUrl)->Option.getOr(storedAccount)
  SessionModeration.configureModerationForAccount(moderationClients(bundle), earlyAccount)
  let aa = prefetchAge(bundle)
  let account = await finishPreparation(bundle, Promise.all2((gates, aa)), () =>
    accountFromSession(session, storedAccount.pdsUrl)->Option.getOr(storedAccount)
  )
  hooks.arm()
  {account, bundle}
}

type loginInput = {service: string, identifier: string, password: string, authFactorToken?: string}

// SDK consumes the same hook object plus creation credentials; keep arm/kill
// on that raw options object as in the original spread.
type loginWithHooks = {
  ...hooks,
  service: string,
  identifier: string,
  password: string,
  authFactorToken?: string,
  allowTakendown: bool,
}

external asLoginOptions: loginWithHooks => PasswordSession.loginOptions<
  Fetch.input,
  Fetch.init,
  Fetch.response,
> = "%identity"

let createSessionBundleAndLogin = async (
  {service, identifier, password, ?authFactorToken}: loginInput,
  onSessionChange,
) => {
  let (deferred, getBundle) = deferredBundle()
  let accountDid = ref("")
  let hooks = makeSessionHooks({onSessionChange, getBundle, getDid: () => accountDid.contents})
  let {fetch, ?onUpdated, ?onDeleted, ?onUpdateFailure, arm, kill} = hooks
  let loginOptions: loginWithHooks = {
    fetch,
    ?onUpdated,
    ?onDeleted,
    ?onUpdateFailure,
    arm,
    kill,
    service,
    identifier,
    password,
    ?authFactorToken,
    allowTakendown: true,
  }
  let session = await PasswordSession.login(asLoginOptions(loginOptions))
  let bundle = buildBundle(session, None)
  deferred := Some(bundle)
  registerBundleKillSwitch(bundle, hooks.kill)
  let earlyAccount = sessionDataToSessionAccountOrThrow(session)
  accountDid := earlyAccount.did
  let gates = refreshGates({strategy: #"prefer-fresh-gates"})
  SessionModeration.configureModerationForAccount(moderationClients(bundle), earlyAccount)
  let aa = prefetchAge(bundle)
  let account = await finishPreparation(bundle, Promise.all2((gates, aa)), () =>
    sessionDataToSessionAccountOrThrow(session)
  )
  hooks.arm()
  {account, bundle}
}

let createSessionBundleFromStoredAccount = (
  storedAccount: SessionAccount.t,
  onSessionChange,
  shouldActivate,
) => {
  let (deferred, getBundle) = deferredBundle()
  let hooks = makeSessionHooks({onSessionChange, getBundle, getDid: () => storedAccount.did})
  let session = PasswordSession.make(
    SessionData.sessionAccountToSessionData(storedAccount),
    asSdkHooks(hooks),
  )
  let bundle = buildBundle(session, storedAccount.pdsUrl)
  deferred := Some(bundle)
  registerBundleKillSwitch(bundle, hooks.kill)
  SessionModeration.configureModerationForAccount(moderationClients(bundle), storedAccount)
  let account = if PasswordSession.destroyed(session) {
    storedAccount
  } else {
    accountFromSession(session, storedAccount.pdsUrl)->Option.getOr(storedAccount)
  }
  let allowed = switch shouldActivate {
  | Some(guard) => guard(bundle, account)
  | None => true
  }
  if !allowed {
    disposeActive(bundle)
    None
  } else {
    hooks.arm()
    Some({account, bundle})
  }
}

let isSignupQueued = SessionData.isSignupQueued
let sessionAccountToSessionData = SessionData.sessionAccountToSessionData
let sessionDataToSessionAccount = SessionData.sessionDataToSessionAccount
let networkAwareFetch = SessionNetwork.networkAwareFetch
