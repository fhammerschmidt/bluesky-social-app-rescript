module Factory = RescriptAtproto.Client.Factory
module PasswordSession = RescriptAtproto.PasswordSession
type agent = LexClient.agent

@module("#/lib/constants") @scope("BLUESKY_PROXY_HEADER")
external appviewProxy: unit => string = "get"

@module("#/lib/constants") external chatProxy: string = "CHAT_PROXY_SERVICE"
@module("#/lib/constants") external publicService: string = "PUBLIC_BSKY_SERVICE"

let buildAppviewClient = agent =>
  LexClient.createLexClient(
    agent,
    Some({
      service: Null.make(appviewProxy()),
      includeDeviceSessionHeaders: true,
      validateResponse: false,
    }),
  )

let buildPdsClient = agent => LexClient.createLexClient(agent, Some({appLabelers: Null.null}))

let buildChatClient = agent =>
  LexClient.createLexClient(
    agent,
    Some({
      service: Null.make(chatProxy),
      includeDeviceSessionHeaders: true,
      validateResponse: false,
    }),
  )

let buildFirstPartyProxyClient = agent =>
  LexClient.createLexClient(agent, Some({includeDeviceSessionHeaders: true}))

let buildThirdPartyProxyClient = agent =>
  LexClient.createLexClient(agent, Some({appLabelers: Null.null}))

// Keep the PasswordSession as the sole auth/refresh core. Resolve only the URL
// to the stored PDS until a subsequent session construction chooses another.
let routeSessionToPds = (session, pdsUrl): agent => {
  let wrapper: Factory.agentRecord<Fetch.init, Fetch.response> = {
    did: None,
    fetchHandler: (path, init) =>
      PasswordSession.fetchHandler(session, Url.makeWithBase(path, pdsUrl)->Url.href, init),
  }
  let wrapper = JsObject.defineGetter(
    wrapper,
    "did",
    {get: () => Some(PasswordSession.did(session)), enumerable: true, configurable: true},
  )
  Factory.fromAgentRecord(wrapper)
}

// Native Error subclass is the original class; callers rely on instanceof.
type errorConstructor

@module("./NotAuthenticatedError")
external errorConstructor: errorConstructor = "NotAuthenticatedError"

@module("./NotAuthenticatedError") @new
external notAuthenticated: unit => JsError.t = "NotAuthenticatedError"

let \"NotAuthenticatedError" = errorConstructor

let unauthenticated = ref(None)

let getUnauthenticatedThrowingClient = () =>
  switch unauthenticated.contents {
  | Some(client) => client
  | None =>
    let wrapper: Factory.agentRecord<Fetch.init, Fetch.response> = {
      did: None,
      fetchHandler: (_, _) => JsExn.throw(notAuthenticated()),
    }
    let client = LexClient.createLexClient(Factory.fromAgentRecord(wrapper), None)
    unauthenticated := Some(client)
    client
  }

let publicClient = ref(None)

let getPublicAppviewClient = () =>
  switch publicClient.contents {
  | Some(client) => client
  | None =>
    let agent = Factory.fromAgentConfig({
      service: publicService,
      fetch: SessionNetwork.networkAwareFetch,
    })
    let client = LexClient.createLexClient(
      agent,
      Some({includeDeviceSessionHeaders: true, validateResponse: false}),
    )
    publicClient := Some(client)
    client
  }
