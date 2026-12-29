type state = {uris: Set.t<string>, recentlyUnhiddenUris: Set.t<string>}
type api = {addHiddenReplyUri: string => unit, removeHiddenReplyUri: string => unit}
type props = {children: React.element}
type mergeProps = {threadgateRecord: Nullable.t<ThreadgatePolicy.record>}

let \"Provider": React.component<props>
let useThreadgateHiddenReplyUris: unit => state
let useThreadgateHiddenReplyUrisAPI: unit => api
@send external addHiddenReplyUri: (api, string) => unknown = "addHiddenReplyUri"
@send external removeHiddenReplyUri: (api, string) => unknown = "removeHiddenReplyUri"
let useMergedThreadgateHiddenReplies: mergeProps => Set.t<string>
let useMergeThreadgateHiddenReplies: unit => Nullable.t<ThreadgatePolicy.record> => Set.t<string>

let make: React.component<props>
