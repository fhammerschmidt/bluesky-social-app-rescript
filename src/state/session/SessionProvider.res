module PasswordSession = RescriptAtproto.PasswordSession
module Client = RescriptAtproto.Client
module Log = SessionLogging
module Bundle = SessionBundleTypes

type analytics
type sessionMetadata = {did: string, isBskyPds: bool}
type metadata = {session: option<sessionMetadata>}
type loginMetric = {logContext: SessionContextTypes.loginContext, withPassword: bool}
type logoutMetric = {logContext: SessionContextTypes.logoutContext, scope: [#current | #every]}

@module("#/analytics") external useAnalyticsBase: unit => analytics = "useAnalyticsBase"

@module("#/analytics") @scope("utils")
external accountToSessionMetadata: option<SessionAccount.t> => option<sessionMetadata> =
  "accountToSessionMetadata"

@module("#/analytics") @scope("utils") external useMeta: metadata => metadata = "useMeta"

@send
external metricBegin: (analytics, @as("account:create:begin") _, dict<unit>) => unit = "metric"

@send
external metricCreated: (
  analytics,
  @as("account:create:success") _,
  SessionContextTypes.signupMetrics,
  metadata,
) => unit = "metric"

@send
external metricLoggedIn: (analytics, @as("account:loggedIn") _, loginMetric, metadata) => unit =
  "metric"

@send
external metricLoggedOut: (analytics, @as("account:loggedOut") _, logoutMetric, metadata) => unit =
  "metric"

module AnalyticsContext = {
  type props = {metadata: metadata, children: React.element}
  @module("#/analytics") external make: React.component<props> = "AnalyticsContext"
}

@module("#/state/events") external emitSessionDropped: unit => unit = "emitSessionDropped"

type getSessionResponse = {did: string, emailConfirmed?: bool, emailAuthFactor?: bool}

@module("#/lexicons") @scope(("com", "atproto", "server"))
external getSession: Client.method<dict<unit>, getSessionResponse> = "getSession"

@val external dev: bool = "__DEV__"
type debugWindow
@val external window: debugWindow = "window"
@set external setDebugBundle: (debugWindow, Bundle.view) => unit = "bundle"

module StateProvider = {
  let make = React.Context.provider(SessionContexts.stateContext)
}

module BundleProvider = {
  let make = React.Context.provider(SessionContexts.bundleContext)
}

module ApiProvider = {
  let make = React.Context.provider(SessionContexts.apiContext)
}

module CurrentClientProvider = {
  let make = React.Context.provider(SessionContexts.isCurrentSessionClientContext)
}

// Live getters on a destroyed native session throw. Only read data from an
// actual active and not-yet-destroyed session.
let liveData = (bundle: Bundle.view) =>
  switch bundle.session {
  | Nullable.Value(session) if !PasswordSession.destroyed(session) =>
    Some(PasswordSession.data(session))
  | _ => None
  }

let currentAccount = (state: SessionReducerTypes.state) =>
  state.accounts->Array.find(account => Some(account.did) === state.currentBundleState.did)

let metadataForAccount = account => {session: accountToSessionMetadata(account)}

type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) => {
  let analytics = useAnalyticsBase()
  let cancelPendingTask = SessionContexts.useOneTaskAtATime()
  let (store, _) = React.useState(SessionStore.make)
  let state = React.useSyncExternalStore(~subscribe=store.subscribe, ~getSnapshot=store.getState)
  let onboardingDispatch = ShellOnboarding.useOnboardingDispatch()
  let failedExpiryTokensRef = React.useRef(Map.make())
  // Session hooks cannot fire until their async factory has armed the bundle.
  // An insertion effect commits this callback before those hooks can run.
  let onSessionChangeRef: React.ref<option<SessionCore.onSessionChange>> = React.useRef(None)

  let onSessionChange = React.useCallback1(
    (activeBundle, accountDid, sessionEvent, sessionData) => {
      let bundle = Bundle.activeView(activeBundle)
      let matchesPersistedSnapshot = ref(None)
      // Only the live bundle may reset failed-generation rescue bookkeeping.
      switch (sessionEvent, sessionData) {
      | (#update, Some(_)) if store.getState().currentBundleState.bundle === bundle =>
        failedExpiryTokensRef.current->Map.get(accountDid)->Option.forEach(Set.clear)
      | _ => ()
      }
      // Hooks receive new SessionData before updating the live getter; retain the
      // stored PDS endpoint when a rotated payload omits didDoc.
      let refreshedAccount = switch (sessionEvent, sessionData) {
      | (#update, Some(data)) =>
        SessionCore.sessionDataToSessionAccount(
          Nullable.make(data),
          data.service,
          store.getState().accounts
          ->Array.find(account => account.did === accountDid)
          ->Option.flatMap(account => account.pdsUrl),
        )
      | _ => None
      }

      // A stale tab may expire a token another tab has already rotated. Bound
      // failed refresh generations to guarantee eventual logout.
      let rescued = if sessionEvent === #expired {
        let current = store.getState()
        switch sessionData->Option.map(data => data.refreshJwt) {
        | Some(dyingRefreshJwt)
          if current.currentBundleState.bundle === bundle &&
          current.currentBundleState.did === Some(accountDid) &&
          dyingRefreshJwt !== "" =>
          let failedSet = switch failedExpiryTokensRef.current->Map.get(accountDid) {
          | Some(set) => set
          | None =>
            let set = Set.make()
            failedExpiryTokensRef.current->Map.set(accountDid, set)->ignore
            set
          }
          failedSet->Set.add(dyingRefreshJwt)->ignore
          let persistedCandidate =
            PersistedStore.readLatest(PersistedSchema.Key.session).accounts->Array.find(account =>
              account.did === accountDid
            )
          matchesPersistedSnapshot := Some(
            persistedCandidate->Option.flatMap(account => account.refreshJwt) ===
              Some(dyingRefreshJwt),
          )
          let reducerCandidate = current.accounts->Array.find(account => account.did === accountDid)
          let candidate = SessionExpiryRescue.pickExpiryRescueCandidate({
            dyingRefreshJwt,
            candidates: [persistedCandidate, reducerCandidate],
            failedRefreshJwts: failedSet,
          })
          switch candidate {
          | Some(candidate) =>
            // This callback has been committed before the rescue can run.
            let onSessionChange = onSessionChangeRef.current->Option.getOrThrow
            switch SessionCore.createSessionBundleFromStoredAccount(
              candidate,
              onSessionChange,
              None,
            ) {
            | Some({bundle, account}) =>
              store.dispatch(
                ReplacedCurrentBundle({newBundle: Bundle.activeView(bundle), newAccount: account}),
              )
              true
            | None => false
            }
          | None => false
          }
        | _ => false
        }
      } else {
        false
      }

      if !rescued {
        // Only a current bundle may report session loss.
        if sessionEvent === #expired && store.getState().currentBundleState.bundle === bundle {
          let matchesCurrentSnapshot = switch sessionData->Option.map(data => data.refreshJwt) {
          | Some(refreshJwt) if refreshJwt !== "" =>
            Some(
              store.getState().accounts
              ->Array.find(account => account.did === accountDid)
              ->Option.flatMap(account => account.refreshJwt) === Some(refreshJwt),
            )
          | _ => None
          }
          SessionCore.reportFailure(
            activeBundle,
            {
              phase: #active,
              ?matchesCurrentSnapshot,
              matchesPersistedSnapshot: ?matchesPersistedSnapshot.contents,
            },
          )
          emitSessionDropped()
        }
        store.dispatch(ReceivedSessionEvent({bundle, refreshedAccount, accountDid, sessionEvent}))
      }
    },
    [store],
  )

  React.useInsertionEffect1(() => {
    onSessionChangeRef.current = Some(onSessionChange)
    None
  }, [onSessionChange])

  let createAccount = React.useCallback4(async (params, metrics) => {
    Log.addSessionDebugLog(MethodStart({method: #createAccount}))
    let signal = cancelPendingTask()
    analytics->metricBegin(dict{})
    let {bundle, account} = await CreateAccount.createSessionBundleAndCreateAccount(
      params,
      onSessionChange,
    )
    let bundle = Bundle.activeView(bundle)
    if Abort.aborted(signal) {
      SessionCore.disposeBundle(bundle)
    } else {
      store.dispatch(SwitchedToAccount({newBundle: bundle, newAccount: account}))
      analytics->metricCreated(metrics, metadataForAccount(Some(account)))
      Log.addSessionDebugLog(
        MethodEnd({method: #createAccount, account: ?Log.redactAccount(Some(account))}),
      )
    }
  }, (analytics, store, onSessionChange, cancelPendingTask))

  let login = React.useCallback4(async (params, logContext) => {
    Log.addSessionDebugLog(MethodStart({method: #login}))
    let signal = cancelPendingTask()
    let {bundle, account} = await SessionCore.createSessionBundleAndLogin(params, onSessionChange)
    let bundle = Bundle.activeView(bundle)
    if Abort.aborted(signal) {
      SessionCore.disposeBundle(bundle)
    } else {
      store.dispatch(SwitchedToAccount({newBundle: bundle, newAccount: account}))
      analytics->metricLoggedIn({logContext, withPassword: true}, metadataForAccount(Some(account)))
      Log.addSessionDebugLog(
        MethodEnd({method: #login, account: ?Log.redactAccount(Some(account))}),
      )
    }
  }, (analytics, store, onSessionChange, cancelPendingTask))

  let logoutCurrentAccount = React.useCallback4(logContext => {
    Log.addSessionDebugLog(MethodStart({method: #logout}))
    cancelPendingTask()->ignore
    let prevState = store.getState()
    store.dispatch(LoggedOutCurrentAccount({}))
    analytics->metricLoggedOut(
      {logContext, scope: #current},
      metadataForAccount(currentAccount(prevState)),
    )
    Log.addSessionDebugLog(MethodEnd({method: #logout}))
    switch prevState.currentBundleState.did {
    | Some(did) if did !== "" =>
      Data.clearAgeAssuranceServerDataForDid({did: did})
      PersistedQueryStorage.clearPersistedQueryStorage(did)->ignore
    | _ => ()
    }
    onboardingDispatch(Skip({}))
  }, (analytics, store, cancelPendingTask, onboardingDispatch))

  let logoutEveryAccount = React.useCallback4(logContext => {
    Log.addSessionDebugLog(MethodStart({method: #logout}))
    cancelPendingTask()->ignore
    let prevState = store.getState()
    store.dispatch(LoggedOutEveryAccount({}))
    analytics->metricLoggedOut(
      {logContext, scope: #every},
      metadataForAccount(currentAccount(prevState)),
    )
    Log.addSessionDebugLog(MethodEnd({method: #logout}))
    Data.clearAgeAssuranceServerDataForAll()
    for account of prevState.accounts->Array.asIterable {
      PersistedQueryStorage.clearPersistedQueryStorage(account.did)->ignore
    }
    onboardingDispatch(Skip({}))
  }, (store, cancelPendingTask, onboardingDispatch, analytics))

  let resumeSession = React.useCallback4(async (storedAccount, isSwitchingAccounts) => {
    Log.addSessionDebugLog(
      MethodStart({method: #resumeSession, account: ?Log.redactAccount(Some(storedAccount))}),
    )
    let signal = cancelPendingTask()
    let {bundle, account} = await SessionCore.createSessionBundleAndResume(
      storedAccount,
      onSessionChange,
    )
    let bundle = Bundle.activeView(bundle)
    if Abort.aborted(signal) {
      SessionCore.disposeBundle(bundle)
    } else {
      // Another tab can clear/remove the account while resume is pending.
      let latest = store.getState()
      switch latest.accounts
      ->Array.find(item => item.did === account.did)
      ->Option.flatMap(item => item.refreshJwt) {
      | Some(token) if token !== "" =>
        store.dispatch(SwitchedToAccount({newBundle: bundle, newAccount: account}))
        Log.addSessionDebugLog(
          MethodEnd({method: #resumeSession, account: ?Log.redactAccount(Some(account))}),
        )
        if isSwitchingAccounts === Some(true) {
          onboardingDispatch(Skip({}))
        }
      | _ => SessionCore.disposeBundle(bundle)
      }
    }
  }, (store, onSessionChange, cancelPendingTask, onboardingDispatch))

  let partialRefreshSession = React.useCallback2(async () => {
    // Read the live bundle, not a render snapshot. A dispatch may already have
    // disposed the old session before the next render.
    let bundle = store.getState().currentBundleState.bundle
    let signal = cancelPendingTask()
    let data = await bundle.pdsClient->Client.call(getSession, dict{})
    if !Abort.aborted(signal) {
      // Use DID from the response; a disposed session's getters would throw.
      store.dispatch(
        PartialRefreshSession({
          accountDid: data.did,
          patch: {emailConfirmed: ?data.emailConfirmed, emailAuthFactor: ?data.emailAuthFactor},
        }),
      )
    }
  }, (store, cancelPendingTask))

  let refreshSession = React.useCallback1(async () => {
    let bundle = store.getState().currentBundleState.bundle
    switch bundle.session {
    | Nullable.Value(session) =>
      let before = PasswordSession.data(session)
      let after = await PasswordSession.refresh(session)

      // A transient failure resolves to the same SessionData object. A caller
      // must not treat a no-op rotation as success.
      if after === before {
        JsExn.throw(JsError.make("Failed to refresh session"))
      }
      if store.getState().currentBundleState.bundle !== bundle {
        JsExn.throw(JsError.make("The session changed while it was being refreshed"))
      }
      // Return the newly rotated snapshot without waiting for React to render.
      SessionCore.sessionDataToSessionAccount(Nullable.make(after), after.service, None)
    | _ => None
    }
  }, [store])

  let removeAccount = React.useCallback2(account => {
    Log.addSessionDebugLog(
      MethodStart({method: #removeAccount, account: ?Log.redactAccount(Some(account))}),
    )
    cancelPendingTask()->ignore
    store.dispatch(RemovedAccount({accountDid: account.did}))
    Log.addSessionDebugLog(
      MethodEnd({method: #removeAccount, account: ?Log.redactAccount(Some(account))}),
    )
    Data.clearAgeAssuranceServerDataForDid({did: account.did})
    PersistedQueryStorage.clearPersistedQueryStorage(account.did)->ignore
  }, (store, cancelPendingTask))

  React.useEffect5(() => Some(
    PersistedStore.onUpdate(PersistedSchema.Key.session, synced => {
      Log.addSessionDebugLog(PersistedReceive({data: Log.redactPersistedSession(synced)}))
      let syncedCurrentDid = synced.currentAccount->Option.map(account => account.did)
      store.dispatch(SyncedAccounts({syncedAccounts: synced.accounts, syncedCurrentDid}))
      let syncedAccount =
        synced.accounts->Array.find(account => Some(account.did) === syncedCurrentDid)
      // Cancel pending work on cross-tab logout, not between logged-out tabs.
      let syncedDid = switch syncedAccount {
      | Some(account) if account.refreshJwt->Option.getOr("") !== "" => Some(account.did)
      | _ => None
      }
      if syncedDid === None && state.currentBundleState.did !== None {
        cancelPendingTask()->ignore
      }
      switch syncedAccount {
      | Some(account) if account.refreshJwt->Option.getOr("") !== "" =>
        if Some(account.did) !== state.currentBundleState.did {
          resumeSession(account, None)->ignore
        } else {
          // The leader already rotated these tokens; rebuild the immutable native
          // session, avoiding needless replacement for unrelated account updates.
          let prevBundle = state.currentBundleState.bundle
          let live = liveData(prevBundle)
          let alreadyCurrent = switch live {
          | Some(live) =>
            Some(live.accessJwt) === account.accessJwt &&
              Some(live.refreshJwt) === account.refreshJwt
          | None => false
          }
          if !alreadyCurrent {
            let rebuilt = SessionCore.createSessionBundleFromStoredAccount(
              account,
              onSessionChange,
              Some(
                (newBundle, _) => {
                  let current = store.getState()
                  let latestAccount =
                    current.accounts->Array.find(latest => latest.did === account.did)
                  let isCurrent =
                    current.currentBundleState.bundle === prevBundle &&
                    latestAccount->Option.flatMap(latest => latest.accessJwt) ===
                      account.accessJwt &&
                    latestAccount->Option.flatMap(latest => latest.refreshJwt) ===
                      account.refreshJwt
                  if isCurrent {
                    Log.addSessionDebugLog(
                      BundlePatch({
                        bundleId: Log.getBundleId(Bundle.activeView(newBundle)),
                        prevSession: Log.redactSessionData(liveData(prevBundle)),
                        nextSession: Log.redactSessionData(
                          Some(PasswordSession.data(newBundle.session)),
                        ),
                      }),
                    )
                  }
                  isCurrent
                },
              ),
            )
            switch rebuilt {
            | Some({bundle, account}) =>
              store.dispatch(
                ReplacedCurrentBundle({newBundle: Bundle.activeView(bundle), newAccount: account}),
              )
            | None => ()
            }
          }
        }
      | _ => ()
      }
    }),
  ), (store, state, resumeSession, onSessionChange, cancelPendingTask))

  let stateContext = React.useMemo1((): SessionAccount.session => {
    accounts: state.accounts,
    currentAccount: currentAccount(state),
    hasSession: JsValue.isTruthy(state.currentBundleState.did),
  }, [state])
  let api = ReactState.useMemo8((): SessionContextTypes.api => {
    createAccount,
    login,
    logoutCurrentAccount,
    logoutEveryAccount,
    resumeSession,
    removeAccount,
    partialRefreshSession,
    refreshSession,
  }, (
    createAccount,
    login,
    logoutCurrentAccount,
    logoutEveryAccount,
    resumeSession,
    removeAccount,
    partialRefreshSession,
    refreshSession,
  ))

  let bundle = state.currentBundleState.bundle
  // Call-time check stays valid even during removal of the old session subtree.
  let isCurrentSessionClient = React.useCallback1(client => {
    let {currentBundleState} = store.getState()
    let currentBundle = currentBundleState.bundle
    JsValue.isTruthy(currentBundleState.did) &&
    (currentBundle.appviewClient === client ||
    currentBundle.firstPartyProxyClient === client ||
    currentBundle.thirdPartyProxyClient === client)
  }, [store])

  React.useEffect1(() => {
    if dev && AppEnv.isWeb {
      window->setDebugBundle(bundle)
    }
    None
  }, [bundle])

  let currentBundleRef = React.useRef(bundle)
  // Replaced bundles are disposed only after the commit so outgoing consumers
  // can still render against them; reducer identity drops stale callbacks.
  React.useEffect1(() => {
    if currentBundleRef.current !== bundle {
      let prevBundle = currentBundleRef.current
      currentBundleRef.current = bundle
      Log.addSessionDebugLog(
        BundleSwitch({
          prevBundleId: Log.getBundleId(prevBundle),
          nextBundleId: Log.getBundleId(bundle),
        }),
      )
      SessionCore.disposeBundle(prevBundle)
    }
    None
  }, [bundle])

  // React Compiler memoizes this subtree in the original TS provider. Preserve
  // its analytics identity when unrelated accounts or the parent rerender.
  let metadata = React.useMemo1(
    () => metadataForAccount(stateContext.currentAccount),
    [stateContext.currentAccount],
  )
  let metadata = useMeta(metadata)
  let content = React.useMemo3(() =>
    <AnalyticsContext metadata>
      <CurrentClientProvider value=isCurrentSessionClient>
        {children->Option.getOr(React.null)}
      </CurrentClientProvider>
    </AnalyticsContext>
  , (metadata, isCurrentSessionClient, children))
  <BundleProvider value={Null.make(bundle)}>
    <StateProvider value=stateContext>
      <ApiProvider value=api>{content}</ApiProvider>
    </StateProvider>
  </BundleProvider>
}

let \"Provider" = make
