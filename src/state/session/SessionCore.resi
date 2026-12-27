type clients<'session> = {
  session: 'session,
  appviewClient: RescriptAtproto.Client.t,
  pdsClient: RescriptAtproto.Client.t,
  chatClient: RescriptAtproto.Client.t,
  firstPartyProxyClient: RescriptAtproto.Client.t,
  thirdPartyProxyClient: RescriptAtproto.Client.t,
}

type bundle<'session> = {...clients<'session>, service: Url.t}
type activeBundle = bundle<RescriptAtproto.PasswordSession.t>
type publicBundle = bundle<Null.t<unit>>
type bundleView = bundle<Nullable.t<RescriptAtproto.PasswordSession.t>>

type onSessionChange = (
  activeBundle,
  string,
  SessionReducerTypes.sessionEvent,
  option<RescriptAtproto.PasswordSession.data>,
) => unit

type snapshot = {account: SessionAccount.t, bundle: activeBundle}

type hookInput = {
  onSessionChange: onSessionChange,
  getBundle: unit => activeBundle,
  getDid: unit => string,
}

type hooks = {
  ...RescriptAtproto.PasswordSession.resumeOptions<Fetch.input, Fetch.init, Fetch.response>,
  arm: unit => unit,
  kill: unit => unit,
}

type loginInput = {service: string, identifier: string, password: string, authFactorToken?: string}
let registerBundleKillSwitch: (activeBundle, unit => unit) => unit
let buildBundle: (RescriptAtproto.PasswordSession.t, option<string>) => activeBundle
let makeSessionHooks: hookInput => hooks
let createPublicSessionBundle: unit => publicBundle
let finishPreparation: (activeBundle, promise<'preparation>, unit => 'result) => promise<'result>
let createSessionBundleAndResume: (SessionAccount.t, onSessionChange) => promise<snapshot>
let createSessionBundleAndLogin: (loginInput, onSessionChange) => promise<snapshot>

let createSessionBundleFromStoredAccount: (
  SessionAccount.t,
  onSessionChange,
  option<(activeBundle, SessionAccount.t) => bool>,
) => option<snapshot>

let sessionDataToSessionAccountOrThrow: RescriptAtproto.PasswordSession.t => SessionAccount.t
let disposeBundle: bundleView => unit
let isSignupQueued: option<string> => bool
let sessionAccountToSessionData: SessionAccount.t => RescriptAtproto.PasswordSession.data

let sessionDataToSessionAccount: (
  Nullable.t<RescriptAtproto.PasswordSession.data>,
  string,
  option<string>,
) => option<SessionAccount.t>

let networkAwareFetch: Fetch.requestFn

type refreshOptions = {strategy: [#"prefer-low-latency" | #"prefer-fresh-gates"]}
let refreshGates: refreshOptions => promise<unit>
let deferredBundle: unit => (ref<option<activeBundle>>, unit => activeBundle)
let configureModeration: (activeBundle, SessionAccount.t) => unit
let prefetchAge: activeBundle => promise<array<JsPromise.settlement<unit>>>
let logFailure: (JsPromise.reason, string) => unit
