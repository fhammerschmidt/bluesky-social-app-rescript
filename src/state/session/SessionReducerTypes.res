// The reducer retains the actual bundle object; stale callback rejection uses identity.
type bundle = SessionBundleTypes.view
type bundleState = {bundle: bundle, did: option<string>}

type state = {
  accounts: array<SessionAccount.t>,
  currentBundleState: bundleState,
  mutable needsPersist: bool,
}

type sessionEvent = [#update | #expired | #"network-error"]
type emailPatch = {emailConfirmed?: bool, emailAuthFactor?: bool}

@tag("type")
type action =
  | @as("received-session-event")
  ReceivedSessionEvent({
      bundle: bundle,
      accountDid: string,
      refreshedAccount: option<SessionAccount.t>,
      sessionEvent: sessionEvent,
    })
  | @as("switched-to-account") SwitchedToAccount({newBundle: bundle, newAccount: SessionAccount.t})
  | @as("replaced-current-bundle")
  ReplacedCurrentBundle({newBundle: bundle, newAccount: SessionAccount.t})
  | @as("removed-account") RemovedAccount({accountDid: string})
  | @as("logged-out-current-account") LoggedOutCurrentAccount({})
  | @as("logged-out-every-account") LoggedOutEveryAccount({})
  | @as("synced-accounts")
  SyncedAccounts({syncedAccounts: array<SessionAccount.t>, syncedCurrentDid: option<string>})
  | @as("partial-refresh-session") PartialRefreshSession({accountDid: string, patch: emailPatch})
