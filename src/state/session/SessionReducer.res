@module("./session-core")
external createPublicSessionBundle: unit => SessionReducerTypes.bundle = "createPublicSessionBundle"

type temporaryClient = {client: RescriptAtproto.Client.t, service: string, handle: string}

@module("./util")
external createTemporaryClientsAndResume: array<SessionAccount.t> => promise<
  array<temporaryClient>,
> = "createTemporaryClientsAndResume"

@module("#/lib/notifications/notifications")
external unregisterPushToken: array<temporaryClient> => promise<unit> = "unregisterPushToken"

type pushLog = {did: string}
type pushFailure = {did: string, error: JsPromise.reason}
type pushFailureAll = {error: JsPromise.reason}

@module("#/lib/notifications/util") @scope("logger")
external pushDebug: (string, pushLog) => unit = "debug"

@module("#/lib/notifications/util") @scope("logger")
external pushDebugNoContext: string => unit = "debug"

@module("#/lib/notifications/util") @scope("logger")
external pushErrorAll: (string, pushFailureAll) => unit = "error"

@module("#/lib/notifications/util") @scope("logger")
external pushError: (string, pushFailure) => unit = "error"

@val @scope("JSON")
external serializeAccount: option<SessionAccount.t> => option<string> = "stringify"

let revokePush = (accounts, did: option<string>) =>
  createTemporaryClientsAndResume(accounts)
  ->JsPromise.thenMap(clients => unregisterPushToken(clients))
  ->JsPromise.thenDo(_ =>
    switch did {
    | Some(did) => pushDebug("Push token unregistered", {did: did})
    | None => pushDebugNoContext("Push token unregistered")
    }
  )
  ->JsPromise.catchRaw(error =>
    switch did {
    | Some(did) => pushError("Failed to unregister push token", {did, error})
    | None => pushErrorAll("Failed to unregister push token", {error: error})
    }
  )
  ->ignore

// Persisted snapshots may hold forward-compatible fields from newer clients.
// Update only the selected account's fields, retaining the original raw data.
module AccountCopy: {
  let update: (SessionAccount.t, 'patch) => SessionAccount.t
} = {
  external fromFields: dict<unknown> => SessionAccount.t = "%identity"

  let update = (account, patch) =>
    if AppEnv.isWeb {
      let fields = dict{}
      JsObject.copyOwnEnumerableTo(fields, account)
      JsObject.copyOwnEnumerableTo(fields, patch)
      fromFields(fields)
    } else {
      JsObject.copyWithOverrides(account, patch)
    }
}

type clearedTokens = {refreshJwt: option<string>, accessJwt: option<string>}
type expiredTokens = {accessJwt: option<string>, refreshJwt: option<string>}
type confirmedFields = {emailConfirmed: option<bool>, emailAuthFactor: option<bool>}

let clearTokens = account =>
  AccountCopy.update(account, ({refreshJwt: None, accessJwt: None}: clearedTokens))

let createPublicBundleState = (): SessionReducerTypes.bundleState => {
  bundle: createPublicSessionBundle(),
  did: None,
}

let getInitialState = persistedAccounts => {
  SessionReducerTypes.accounts: persistedAccounts,
  currentBundleState: createPublicBundleState(),
  needsPersist: false,
}

let reduce = (state: SessionReducerTypes.state, action: SessionReducerTypes.action) =>
  switch action {
  | ReceivedSessionEvent({bundle, accountDid, refreshedAccount, sessionEvent}) =>
    // Ignore both stale session callbacks and transient network errors.
    if bundle !== state.currentBundleState.bundle || sessionEvent === #"network-error" {
      state
    } else {
      switch state.accounts->Array.find(account => account.did === accountDid) {
      | None => state
      | Some(existingAccount)
        if serializeAccount(Some(existingAccount)) === serializeAccount(refreshedAccount) => state
      | Some(_) => {
          accounts: state.accounts->Array.map(account =>
            if account.did === accountDid {
              switch refreshedAccount {
              | Some(refreshed) => refreshed
              | None =>
                AccountCopy.update(account, ({accessJwt: None, refreshJwt: None}: expiredTokens))
              }
            } else {
              account
            }
          ),
          currentBundleState: switch refreshedAccount {
          | Some(_) => state.currentBundleState
          | None => createPublicBundleState()
          },
          needsPersist: true,
        }
      }
    }
  | SwitchedToAccount({newAccount, newBundle}) => {
      accounts: [
        newAccount,
        ...state.accounts->Array.filter(account => account.did !== newAccount.did),
      ],
      currentBundleState: {did: Some(newAccount.did), bundle: newBundle},
      needsPersist: true,
    }
  | ReplacedCurrentBundle({newBundle, newAccount}) => {
      currentBundleState: {did: state.currentBundleState.did, bundle: newBundle},
      accounts: state.accounts->Array.map(account =>
        account.did === newAccount.did ? newAccount : account
      ),
      needsPersist: false,
    }
  | RemovedAccount({accountDid}) =>
    state.accounts
    ->Array.find(account => account.did === accountDid)
    ->Option.forEach(account => revokePush([account], Some(accountDid)))
    {
      accounts: state.accounts->Array.filter(account => account.did !== accountDid),
      currentBundleState: state.currentBundleState.did === Some(accountDid)
        ? createPublicBundleState()
        : state.currentBundleState,
      needsPersist: true,
    }
  | LoggedOutCurrentAccount(_) =>
    let accountDid = state.currentBundleState.did
    switch accountDid {
    | Some(did) =>
      state.accounts
      ->Array.find(account => account.did === did)
      ->Option.forEach(account => revokePush([account], accountDid))
    | None => ()
    }
    {
      accounts: state.accounts->Array.map(account =>
        Some(account.did) === accountDid ? clearTokens(account) : account
      ),
      currentBundleState: createPublicBundleState(),
      needsPersist: true,
    }
  | LoggedOutEveryAccount(_) =>
    revokePush(state.accounts, None)
    {
      accounts: state.accounts->Array.map(clearTokens),
      currentBundleState: createPublicBundleState(),
      needsPersist: true,
    }
  | SyncedAccounts({syncedAccounts, syncedCurrentDid}) => {
      accounts: syncedAccounts,
      currentBundleState: syncedCurrentDid === state.currentBundleState.did
        ? state.currentBundleState
        : createPublicBundleState(),
      needsPersist: false,
    }
  | PartialRefreshSession({accountDid, patch}) => {
      currentBundleState: state.currentBundleState,
      accounts: state.accounts->Array.map(account =>
        if account.did === accountDid {
          let fields: confirmedFields = {
            emailConfirmed: patch.emailConfirmed->Option.orElse(account.emailConfirmed),
            emailAuthFactor: patch.emailAuthFactor->Option.orElse(account.emailAuthFactor),
          }
          AccountCopy.update(account, fields)
        } else {
          account
        }
      ),
      needsPersist: true,
    }
  }

let reducer = SessionLogging.wrapSessionReducerForLogging(reduce)
