type state = Map.t<string, bool>
type setState = (string, bool) => unit
let useMutedThreads: unit => state
let useIsThreadMuted: (string, option<bool>) => bool
let useSetThreadMute: unit => setState
type threadParams = {root: string}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external muteThread: RescriptAtproto.Client.method<threadParams, unit> = "muteThread"

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external unmuteThread: RescriptAtproto.Client.method<threadParams, unit> = "unmuteThread"

type props = {children?: React.element}
let \"Provider": React.component<props>

let make: React.component<props>
