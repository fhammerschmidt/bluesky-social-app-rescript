type clients<'session> = {
  session: 'session,
  appviewClient: RescriptAtproto.Client.t,
  pdsClient: RescriptAtproto.Client.t,
  chatClient: RescriptAtproto.Client.t,
  firstPartyProxyClient: RescriptAtproto.Client.t,
  thirdPartyProxyClient: RescriptAtproto.Client.t,
}

type bundle<'session> = {...clients<'session>, service: Url.t}
type active = bundle<RescriptAtproto.PasswordSession.t>
type public = bundle<Null.t<unit>>
type view = bundle<Nullable.t<RescriptAtproto.PasswordSession.t>>

// Widen the existing raw bundle, never copy its dynamic service getter or
// break bundle identity (used to reject stale session callbacks).
external activeView: active => view = "%identity"
external publicView: public => view = "%identity"
