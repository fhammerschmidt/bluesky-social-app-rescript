// No raw session or token can occur in a log payload; preserve redacted shape.
type redactedAccount = {
  did: string,
  handle: string,
  active: option<bool>,
  status: option<string>,
  signupQueued: option<bool>,
  hasAccessJwt: bool,
  hasRefreshJwt: bool,
}

type redactedSessionSnapshot = {accounts: array<redactedAccount>, currentDid: option<string>}
type redactedSessionData = {did: string, handle: string, hasAccessJwt: bool, hasRefreshJwt: bool}

let redact = (account: SessionAccount.t): redactedAccount => {
  did: account.did,
  handle: account.handle,
  active: account.active,
  status: account.status,
  signupQueued: account.signupQueued,
  hasAccessJwt: JsValue.isTruthy(account.accessJwt),
  hasRefreshJwt: JsValue.isTruthy(account.refreshJwt),
}

let redactAccount = account => account->Option.map(redact)

let redactState = (state: SessionReducerTypes.state): redactedSessionSnapshot => {
  accounts: state.accounts->Array.map(redact),
  currentDid: state.currentBundleState.did,
}

let redactPersistedSession = (data: PersistedSchema.session): redactedSessionSnapshot => {
  accounts: data.accounts->Array.map(redact),
  currentDid: data.currentAccount->Option.map(account => account.did),
}

let redactSessionData = (data: option<RescriptAtproto.PasswordSession.data>) =>
  data->Option.map((session): redactedSessionData => {
    did: session.did,
    handle: session.handle,
    hasAccessJwt: JsValue.isTruthy(session.accessJwt),
    hasRefreshJwt: JsValue.isTruthy(session.refreshJwt),
  })

// Identity only; never log the bundle or nested credentials.
let bundleIds: WeakMap.t<SessionReducerTypes.bundle, string> = WeakMap.make()
let runId = Math.random()->Float.toString(~radix=36)->String.slice(~start=2)
let nextBundleId = ref(1.0)

let getBundleId = bundle =>
  switch bundleIds->WeakMap.get(bundle) {
  | Some(id) => id
  | None =>
    let id = runId ++ "::" ++ Float.toString(nextBundleId.contents)
    nextBundleId := nextBundleId.contents + 1.0
    bundleIds->WeakMap.set(bundle, id)->ignore
    id
  }

type actionKind = [
  | #"received-session-event"
  | #"switched-to-account"
  | #"replaced-current-bundle"
  | #"removed-account"
  | #"logged-out-current-account"
  | #"logged-out-every-account"
  | #"synced-accounts"
  | #"partial-refresh-session"
]

type redactedAction = {@as("type") kind: actionKind, accountDid?: string}

let redactAction = (action: SessionReducerTypes.action): redactedAction =>
  switch action {
  | ReceivedSessionEvent({accountDid}) => {kind: #"received-session-event", accountDid}
  | RemovedAccount({accountDid}) => {kind: #"removed-account", accountDid}
  | PartialRefreshSession({accountDid}) => {kind: #"partial-refresh-session", accountDid}
  | SwitchedToAccount({newAccount}) => {kind: #"switched-to-account", accountDid: newAccount.did}
  | ReplacedCurrentBundle({newAccount}) => {
      kind: #"replaced-current-bundle",
      accountDid: newAccount.did,
    }
  | SyncedAccounts({syncedCurrentDid}) => {kind: #"synced-accounts", accountDid: ?syncedCurrentDid}
  | LoggedOutCurrentAccount(_) => {kind: #"logged-out-current-account"}
  | LoggedOutEveryAccount(_) => {kind: #"logged-out-every-account"}
  }

type method = [#createAccount | #login | #logout | #resumeSession | #removeAccount]

@tag("type")
type log =
  | @as("reducer:init") ReducerInit({state: redactedSessionSnapshot})
  | @as("reducer:call")
  ReducerCall({
      action: redactedAction,
      prevState: redactedSessionSnapshot,
      nextState: redactedSessionSnapshot,
    })
  | @as("method:start") MethodStart({method: method, account?: redactedAccount})
  | @as("method:end") MethodEnd({method: method, account?: redactedAccount})
  | @as("persisted:broadcast") PersistedBroadcast({data: redactedSessionSnapshot})
  | @as("persisted:receive") PersistedReceive({data: redactedSessionSnapshot})
  | @as("bundle:switch") BundleSwitch({prevBundleId: string, nextBundleId: string})
  | @as("bundle:patch")
  BundlePatch({
      bundleId: string,
      prevSession: option<redactedSessionData>,
      nextSession: option<redactedSessionData>,
    })

// Original no-op diagnostic sinks, never send telemetry in the port.
let addSessionErrorLog = (_did: string, _event: SessionReducerTypes.sessionEvent) => ()
let addSessionDebugLog = (_log: log) => ()

let wrapSessionReducerForLogging = reducer =>
  (prevState, action) => {
    let nextState = reducer(prevState, action)
    let prevState = redactState(prevState)
    let action = redactAction(action)
    let redactedNextState = redactState(nextState)
    addSessionDebugLog(ReducerCall({prevState, action, nextState: redactedNextState}))
    nextState
  }
