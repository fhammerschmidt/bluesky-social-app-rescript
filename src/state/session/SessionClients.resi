type agent = LexClient.agent
type errorConstructor
let \"NotAuthenticatedError": errorConstructor
let buildAppviewClient: agent => RescriptAtproto.Client.t
let buildPdsClient: agent => RescriptAtproto.Client.t
let buildChatClient: agent => RescriptAtproto.Client.t
let buildFirstPartyProxyClient: agent => RescriptAtproto.Client.t
let buildThirdPartyProxyClient: agent => RescriptAtproto.Client.t
let routeSessionToPds: (RescriptAtproto.PasswordSession.t, string) => agent
let getUnauthenticatedThrowingClient: unit => RescriptAtproto.Client.t
let getPublicAppviewClient: unit => RescriptAtproto.Client.t
