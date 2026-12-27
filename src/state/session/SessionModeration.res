type moderationSession = {
  appviewClient: RescriptAtproto.Client.t,
  chatClient: RescriptAtproto.Client.t,
}

@module("#/storage") @scope("account")
external storeLabelers: (array<string>, array<string>) => unit = "set"

@module("#/storage") @scope("account")
external loadLabelers: array<string> => option<array<string>> = "get"

@module("#/lib/constants") external isTestUser: string => bool = "IS_TEST_USER"

type resolveParams = {handle: string}
type resolved = {did: string}

@module("#/lexicons") @scope(("com", "atproto", "identity"))
external resolveHandle: RescriptAtproto.Client.method<resolveParams, resolved> = "resolveHandle"

let saveLabelers = (did, value) => storeLabelers([did, "labelers"], value)

let readLabelers = did =>
  try {loadLabelers([did, "labelers"])} catch {
  | _ => None
  }

let applyLabelersToClient = (client, subscribedDids) =>
  RescriptAtproto.Client.setLabelers(
    client,
    subscribedDids->Array.filter(did => did !== BskyModeration.did),
  )

let switchToBskyAppLabeler = () =>
  ModerationAuthorities.configureGlobalAppLabelers([BskyModeration.did])

let configureModerationForGuest = () => {
  switchToBskyAppLabeler()
  ModerationAuthorities.configureAdditionalModerationAuthorities()
}

let trySwitchToTestAppLabeler = async client => {
  let resolved = await RescriptAtproto.Client.call(
    client,
    resolveHandle,
    {handle: "mod-authority.test"},
  )->JsPromise.catchToOption(_ => ())
  switch resolved {
  | Some({did}) if did !== "" =>
    JsValue.consoleWarn("USING TEST ENV MODERATION")
    ModerationAuthorities.configureGlobalAppLabelers([did])
  | _ => ()
  }
}

let configureModerationForAccount = (bundle: moderationSession, account: SessionAccount.t) => {
  switchToBskyAppLabeler()
  if isTestUser(account.handle) {
    trySwitchToTestAppLabeler(bundle.appviewClient)->ignore
  }
  readLabelers(account.did)
  ->Option.filter(JsValue.isTruthy)
  ->Option.forEach(labelerDids => {
    applyLabelersToClient(bundle.appviewClient, labelerDids)
    applyLabelersToClient(bundle.chatClient, labelerDids)
  })
  ModerationAuthorities.configureAdditionalModerationAuthorities()
}
