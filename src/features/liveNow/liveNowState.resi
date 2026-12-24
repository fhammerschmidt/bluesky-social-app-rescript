let \"DEFAULT_ALLOWED_DOMAINS": array<string>

type config = {
  canGoLive: bool,
  currentAccountAllowedHosts: Set.t<string>,
  defaultAllowedHosts: Set.t<string>,
  allowedHostsExceptionsByDid: Map.t<string, Set.t<string>>,
}

type status = LiveStatusTypes.status
type linkMeta = {url: string}
let useLiveNowConfig: unit => config
let isStatusValidForViewers: (status, config) => bool
let useActorStatus: Nullable.t<Bindings.ProfileModeration.view> => status
let useLiveLinkMetaQuery: Null.t<string> => Bindings.ReactQuery.fullQueryResult<option<linkMeta>>
let useRemoveLiveStatusMutation: unit => Bindings.ReactQuery.fullMutationResult<unit>
