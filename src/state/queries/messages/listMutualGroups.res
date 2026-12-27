module Client = RescriptAtproto.Client
module Types = GroupChatQueryTypes

type keyArgs = {subject: string}
type keyOptions = {}

@module("#/state/queries/util")
external createKey: (string, keyArgs) => (string, keyArgs, keyOptions) = "createQueryKey"

let createListMutualGroupsQueryKey = (args: keyArgs) => createKey("list-mutual-groups", args)
type props = {subject: option<string>, enabled?: bool, limit?: float}
type params = {subject: option<string>, cursor: option<string>, limit: float}
type page = {convos: array<Types.convo>, cursor: option<string>}

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external fetch: Client.method<params, page> = "listMutualGroups"

let useListMutualGroupsQuery = (props: props) => {
  let client = ListQueryContext.useChatClient()
  let subject = props.subject
  let isEnabled = props.enabled !== Some(false) && JsValue.isTruthy(subject)
  let limit = props.limit->Option.getOr(20.0)
  ReactQuery.useInfiniteQuery({
    gcTime: 0.0,
    staleTime: 0.0,
    enabled: isEnabled,
    queryKey: createListMutualGroupsQueryKey({subject: subject->Option.getOr("")}),
    queryFn: async ({pageParam}) =>
      await Client.call(client, fetch, {subject, cursor: pageParam, limit}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
  })
}
