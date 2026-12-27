module Client = RescriptAtproto.Client
module Types = GroupChatQueryTypes

type requestItem = unknown
type page = {requests: array<requestItem>, cursor: option<string>}
type data = {pages: array<page>, pageParams: array<option<string>>}
type props = {enabled?: bool, limit?: float}
type params = {limit: float, cursor: option<string>}
type groupRequest = {convoId: string, owner: ProfileModeration.view}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external listRequests: Client.method<params, page> = "listConvoRequests"

@module("#/lexicons") @scope(("chat", "bsky", "convo", "defs"))
external convoSchema: LexiconBindings.schema<Types.convo> = "convoView"

@module("#/lexicons") @scope(("chat", "bsky", "group", "defs"))
external groupRequestSchema: LexiconBindings.schema<groupRequest> = "joinRequestConvoView"

let \"RQKEY_ROOT" = "convo-request-list"
let \"RQKEY" = limit => (\"RQKEY_ROOT", limit->Option.getOr(10.0))

let useListConvoRequests = (props: option<props>) => {
  let props = props->Option.getOr({})
  let enabled = props.enabled->Option.getOr(true)
  let limit = props.limit->Option.getOr(10.0)
  let client = ListQueryContext.useChatClient()
  ReactQuery.useInfiniteQuery({
    enabled,
    queryKey: \"RQKEY"(Some(limit)),
    queryFn: async ({pageParam}) =>
      await Client.call(client, listRequests, {limit, cursor: pageParam}),
    initialPageParam: None,
    getNextPageParam: page => page.cursor,
  })
}

type requestsOverride = {@as("requests") updatedRequests: array<requestItem>}
type pagesOverride = {@as("pages") updatedPages: array<page>}
type convoTag = {@as("$type") tag: string}
type convoRead = {@as("$type") readTag: string, unreadCount: int}

let updatePages = (old: Nullable.t<data>, f) =>
  switch old {
  | Nullable.Value(data) =>
    Types.copyUpdate(data, () => {
      updatedPages: data.pages->JsArray.map(page =>
        Types.copyUpdate(page, () => {updatedRequests: f(page.requests)})
      ),
    })->Nullable.make
  | _ => old
  }

let optimisticUpdate = (chatId, old, update) =>
  updatePages(old, requests =>
    requests->JsArray.map(item =>
      switch LexiconBindings.asType(convoSchema, item) {
      | Nullable.Value(convo) if convo.id == chatId =>
        Types.copyUpdate(
          update(convo),
          () => {tag: "chat.bsky.convo.defs#convoView"},
        )->JsValue.toUnknown
      | _ => item
      }
    )
  )

let optimisticDelete = (chatId, old) =>
  updatePages(old, requests =>
    requests->Array.filter(item =>
      switch LexiconBindings.asType(convoSchema, item) {
      | Nullable.Value(convo) => convo.id != chatId
      | _ => true
      }
    )
  )

let markAllRead = old =>
  updatePages(old, requests =>
    requests->JsArray.map(item =>
      switch LexiconBindings.asType(convoSchema, item) {
      | Nullable.Value(convo) =>
        Types.copyUpdate(
          convo,
          () => {readTag: "chat.bsky.convo.defs#convoView", unreadCount: 0},
        )->JsValue.toUnknown
      | _ => item
      }
    )
  )

let optimisticDeleteJoinRequest = (convoId, old) =>
  updatePages(old, requests =>
    requests->Array.filter(item =>
      switch LexiconBindings.asType(groupRequestSchema, item) {
      | Nullable.Value(request) => request.convoId != convoId
      | _ => true
      }
    )
  )

let findAllProfilesInQueryData = (queryClient, did) =>
  NativeControl.flatMapGenerator(
    () => {
      let entries: array<(ReactQuery.queryKey, Nullable.t<data>)> = ReactQuery.getQueriesData(
        queryClient,
        {queryKey: [\"RQKEY_ROOT"]},
      )
      entries->Array.asIterable
    },
    ((_, data)) =>
      switch data {
      | Nullable.Value(data) if JsValue.isTruthy(data.pages) =>
        NativeControl.flatMapGenerator(
          () => data.pages->Array.asIterable,
          page =>
            NativeControl.flatMapGenerator(
              () => page.requests->Array.asIterable,
              item =>
                switch LexiconBindings.asType(convoSchema, item) {
                | Nullable.Value(convo) => ListConvoMembers.matchingMembers(convo.members, did)
                | _ =>
                  switch LexiconBindings.asType(groupRequestSchema, item) {
                  | Nullable.Value(request) if ProfileModeration.did(request.owner) == did =>
                    [request.owner]->Array.asIterable
                  | _ => []->Array.asIterable
                  }
                },
            ),
        )
      | _ => []->Array.asIterable
      },
  )
