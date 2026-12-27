module Client = RescriptAtproto.Client

type status = {chatDisabled: bool, canCreateGroups?: bool, groupMemberLimit?: float}

@module("#/lexicons") @scope(("chat", "bsky", "actor"))
external getStatus: Client.method<unit, status> = "getStatus"

@module("#/state/queries") @scope("STALE") external infinity: float = "INFINITY"
@module("#/state/queries") @scope(("STALE", "SECONDS")) external fifteenSeconds: float = "FIFTEEN"

let useChatActorStatusQuery = () => {
  let client = ListQueryContext.useChatClient()
  let hasSession = ListQueryContext.useSession()->ListQueryContext.sessionHasSession
  ReactQuery.useStoredQuery({
    gcTime: infinity,
    staleTime: fifteenSeconds,
    queryKey: StructuredQueryKey.createQueryKey(
      "chat-actor-status",
      dict{},
      Some({persistedVersion: 1.}),
    ),
    queryFn: async () => await Client.callWithoutParams(client, getStatus),
    enabled: hasSession,
  })
}
