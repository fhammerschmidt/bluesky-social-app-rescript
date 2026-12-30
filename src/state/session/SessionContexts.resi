let stateContext: React.Context.t<SessionAccount.session>
let bundleContext: React.Context.t<Null.t<SessionCore.bundleView>>
let apiContext: React.Context.t<SessionContextTypes.api>
let isCurrentSessionClientContext: React.Context.t<RescriptAtproto.Client.t => bool>
let useOneTaskAtATime: unit => unit => Abort.signal
let useSession: unit => SessionAccount.session
let useSessionApi: unit => SessionContextTypes.api
let useRequireAuth: unit => (unit => unknown) => unit
// Check current signed-in appview/proxy clients at call time, including during
// teardown of the old session subtree. Always false when logged out.
let useIsCurrentSessionClient: unit => RescriptAtproto.Client.t => bool
// Logged out, the bundle provides an unauthenticated public appview client.
let useAppviewClient: unit => RescriptAtproto.Client.t
// Account-host requests; logged-out calls throw NotAuthenticatedError before
// network I/O. Use useMaybePdsClient to branch on authentication.
let usePdsClient: unit => RescriptAtproto.Client.t
// Chat requests; logged-out calls throw NotAuthenticatedError.
let useChatClient: unit => RescriptAtproto.Client.t
// PDS proxy to other Bluesky services; pass service on every call.
let useFirstPartyProxyClient: unit => RescriptAtproto.Client.t
// PDS proxy to third-party labelers and feed generators; pass service on every call.
let useThirdPartyProxyClient: unit => RescriptAtproto.Client.t
// Select first-party proxy only for Bluesky moderation services.
let useLabelerProxyClient: option<string> => RescriptAtproto.Client.t
// Return null when logged out; otherwise keep the live account-host client.
let useMaybePdsClient: unit => Null.t<RescriptAtproto.Client.t>
// Return null when logged out; otherwise keep the live chat client.
let useMaybeChatClient: unit => Null.t<RescriptAtproto.Client.t>
let usePublicAppviewClient: unit => RescriptAtproto.Client.t

@module("#/lib/constants")
external isBlueskyModerationService: string => bool = "isBlueskyModerationService"
