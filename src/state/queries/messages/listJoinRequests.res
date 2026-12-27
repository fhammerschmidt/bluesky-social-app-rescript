module Client = RescriptAtproto.Client
module Types = GroupChatQueryTypes

type keyArgs = {convoId: string}
type keyOptions = {}
let \"JOIN_REQUESTS_THRESHOLD" = 20
let queryKeyRoot = "list-join-requests"

@module("#/state/queries/util")
external createKey: (string, keyArgs) => (string, keyArgs, keyOptions) = "createQueryKey"

let createListJoinRequestsQueryKey = (args: keyArgs) => createKey(queryKeyRoot, args)

type request = {requestedBy: ProfileModeration.view}
type page = {requests: array<request>, cursor: option<string>}
type data = {pages: array<page>, pageParams: array<option<string>>}
type params = {convoId: option<string>, cursor: option<string>, limit: int}

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external fetch: Client.method<params, page> = "listJoinRequests"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external incomingRequest: LexiconBindings.schema<unknown> = "logIncomingJoinRequest"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external approveRequest: LexiconBindings.schema<unknown> = "logApproveJoinRequest"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external rejectRequest: LexiconBindings.schema<unknown> = "logRejectJoinRequest"

type bus

@tag("type")
type event =
  | @as("gap") Gap({})
  | @as("logs") Logs({logs: array<unknown>})
  | @as("connect") Connect({})
  | @as("error") Error({error: unknown})

type subscription = {convoId: string}
@module("#/state/messages/events") external useMessagesEventBus: unit => bus = "useMessagesEventBus"
@send external on: (bus, event => unit, subscription) => unit => unit = "on"

type props = {convoId: option<string>, enabled?: bool}

let useListJoinRequestsQuery = (props: props) => {
  let client = ListQueryContext.useChatClient()
  let queryClient = ReactQuery.useQueryClient()
  let messagesBus = useMessagesEventBus()
  let convoId = props.convoId
  let isEnabled = props.enabled !== Some(false) && JsValue.isTruthy(convoId)
  React.useEffect4(() =>
    switch convoId {
    | Some(id) if isEnabled =>
      Some(
        on(
          messagesBus,
          event => {
            switch event {
            | Gap(_) =>
              ReactQuery.invalidateQueries(
                queryClient,
                {queryKey: createListJoinRequestsQueryKey({convoId: id})},
              )->ignore
            | Logs({logs}) =>
              for log of Array.asIterable(logs) {
                if (
                  LexiconBindings.isType(incomingRequest, log) ||
                  LexiconBindings.isType(approveRequest, log) ||
                  LexiconBindings.isType(rejectRequest, log)
                ) {
                  ReactQuery.invalidateQueries(
                    queryClient,
                    {queryKey: createListJoinRequestsQueryKey({convoId: id})},
                  )->ignore
                  break
                }
              }
            | _ => ()
            }
          },
          {convoId: id},
        ),
      )
    | _ => None
    }
  , (isEnabled, convoId, messagesBus, queryClient))
  ReactQuery.useInfiniteQuery({
    enabled: isEnabled,
    queryKey: createListJoinRequestsQueryKey({convoId: convoId->Option.getOr("")}),
    queryFn: async ({pageParam}) =>
      await Client.call(
        client,
        fetch,
        {convoId, cursor: pageParam, limit: \"JOIN_REQUESTS_THRESHOLD"},
      ),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
    staleTime: ListQueryContext.oneMinute,
  })
}
