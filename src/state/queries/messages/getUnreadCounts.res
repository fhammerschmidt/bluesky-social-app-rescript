module Client = RescriptAtproto.Client

type counts = {unreadAcceptedConvos: float, unreadRequestConvos: float}
type params = {includeGroupChats: bool}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external getUnreadCounts: Client.method<params, counts> = "getUnreadCounts"

let rqkeyRoot = "convo-unread-counts"
let \"RQKEY" = includeGroupChats => (rqkeyRoot, includeGroupChats)
let \"RQKEY_PARTIAL" = [rqkeyRoot]
// At the server sentinel cap, a count is no longer exact; the optimistic
// decrement must leave it alone until a real server response arrives.
let \"UNREAD_ACCEPTED_CAP" = 100.0
let \"UNREAD_REQUEST_CAP" = 100.0
@module("#/state/queries") @scope(("STALE", "SECONDS")) external fifteenSeconds: float = "FIFTEEN"

let useUnreadCountsQuery = () => {
  let client = ListQueryContext.useChatClient()
  let hasSession = ListQueryContext.useSession()->ListQueryContext.sessionHasSession
  let includeGroupChats = !AgeAssuranceUi.useAgeAssurance().flags.groupChatDisabled
  ReactQuery.useEnabledStaleQuery({
    queryKey: \"RQKEY"(includeGroupChats),
    queryFn: async () =>
      await Client.call(client, getUnreadCounts, {includeGroupChats: includeGroupChats}),
    staleTime: fifteenSeconds,
    enabled: hasSession,
  })
}

// Preserve raw SDK/cache values and the chat
// header's original nullish fallback for either absence.
@get @return(nullable) external unreadRequestCount: counts => option<float> = "unreadRequestConvos"
