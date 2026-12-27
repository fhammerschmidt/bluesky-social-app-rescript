@module("#/lib/lexClient")
external createClient: RescriptAtproto.PasswordSession.t => RescriptAtproto.Client.t =
  "createLexClient"

type temporaryClient = {client: RescriptAtproto.Client.t, service: string, handle: string}
let isSessionExpired = SessionData.isSessionExpired
let isSignupQueued = SessionData.isSignupQueued

let readLastActiveAccount = () => {
  let {currentAccount, accounts} = PersistedStore.get(PersistedSchema.Key.session)
  let did = currentAccount->Option.map(account => account.PersistedSchema.did)
  accounts->Array.find(account => Some(account.PersistedSchema.did) === did)
}

// A fresh PasswordSession with no lifecycle hooks can rotate its own tokens
// without publishing them to the live account. Only successful resumes are
// used for the single-use push token revocation clients.
let createTemporaryClientsAndResume = async accounts => {
  let settled = await accounts
  ->Array.map(async account => {
    let session = await RescriptAtproto.PasswordSession.resume(
      SessionData.sessionAccountToSessionData(account),
      {fetch: SessionNetwork.networkAwareFetch},
    )
    let client = createClient(session)
    let data = RescriptAtproto.PasswordSession.data(session)
    {client, service: data.service, handle: data.handle}
  })
  ->JsPromise.allSettledTyped
  settled->Array.filterMap(value =>
    switch value {
    | JsPromise.Fulfilled({value}) => Some(value)
    | Rejected(_) => None
    }
  )
}
