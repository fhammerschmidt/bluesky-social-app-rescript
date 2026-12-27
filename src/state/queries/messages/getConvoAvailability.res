module Client = RescriptAtproto.Client

type params = {members: array<string>}
type response = {convo?: DmLexicon.convo, canChat: bool}
type options = {enabled?: bool}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external getConvoAvailability: Client.method<params, response> = "getConvoAvailability"

@module("#/state/queries") @scope("STALE") external infinity: float = "INFINITY"

let \"RQKEY" = did => ("convo-availability", did)

let useGetConvoAvailabilityQuery = (did, options: option<options>) => {
  let client = ListQueryContext.useChatClient()
  let hasSession = ListQueryContext.useSession()->ListQueryContext.sessionHasSession
  let enabled = options->Option.flatMap(options => options.enabled)->Option.getOr(true)
  ReactQuery.useEnabledStaleQuery({
    queryKey: \"RQKEY"(did),
    queryFn: JsPromise.assimilatedAsync(async () =>
      Client.call(client, getConvoAvailability, {members: [did]})
    ),
    staleTime: infinity,
    enabled: enabled && hasSession,
  })
}
