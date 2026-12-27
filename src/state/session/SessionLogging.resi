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

let redactAccount: option<SessionAccount.t> => option<redactedAccount>
let redactState: SessionReducerTypes.state => redactedSessionSnapshot
let redactPersistedSession: PersistedSchema.session => redactedSessionSnapshot
let redactSessionData: option<RescriptAtproto.PasswordSession.data> => option<redactedSessionData>
let getBundleId: SessionReducerTypes.bundle => string
let addSessionErrorLog: (string, SessionReducerTypes.sessionEvent) => unit
let addSessionDebugLog: log => unit

let wrapSessionReducerForLogging: (
  (SessionReducerTypes.state, SessionReducerTypes.action) => SessionReducerTypes.state
) => (SessionReducerTypes.state, SessionReducerTypes.action) => SessionReducerTypes.state
