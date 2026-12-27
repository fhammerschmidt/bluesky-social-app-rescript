module Types = GroupChatQueryTypes
module Core = ConversationListCore
module Client = RescriptAtproto.Client

type filterStatus = [#accepted | #request]
type kindFilter = Core.kindFilter
type lockFilter = Core.lockFilter

type props = {
  enabled?: bool,
  status?: filterStatus,
  readState?: Core.readFilter,
  kind?: kindFilter,
  limit?: float,
  lockStatus?: lockFilter,
}

type params = {
  limit: float,
  cursor: option<string>,
  readState: option<Core.readFilter>,
  kind: option<kindFilter>,
  lockStatus: option<lockFilter>,
  status: option<filterStatus>,
}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external listConvos: Client.method<params, Types.page> = "listConvos"

let \"RQKEY_ROOT" = Core.rootKey
let \"RQKEY" = Core.queryKey
let \"RQKEY_PARTIAL" = Core.partial
let convoMatchesQueryKey = Core.convoMatchesQueryKey
let convoListQueryPredicate = Core.convoPredicate
let optimisticDelete = Core.optimisticDelete
let getConvoFromQueryData = Core.findConvo
let useOnMarkAsRead = Core.useOnMarkAsRead

let useListConvosQuery = (props: option<props>) => {
  let props = props->Option.getOr({})
  let client = ListQueryContext.useChatClient()
  let status = props.status
  let readState = props.readState->Option.getOr(#all)
  let kind = props.kind->Option.getOr(#all)
  let limit = props.limit->Option.getOr(10.0)
  let lockStatus = props.lockStatus
  ReactQuery.useInfiniteQuery({
    enabled: ?props.enabled,
    queryKey: Core.queryKey(
      status->Option.map(value => (value :> Core.statusFilter))->Option.getOr(#all),
      Some(readState),
      Some(kind),
      lockStatus,
      Some(limit),
    ),
    queryFn: async ({pageParam}) =>
      await Client.call(
        client,
        listConvos,
        {
          limit,
          cursor: pageParam,
          readState: readState == #unread ? Some(#unread) : None,
          kind: kind == #all ? None : Some(kind),
          lockStatus,
          status,
        },
      ),
    initialPageParam: None,
    getNextPageParam: lastPage => lastPage.cursor,
  })
}

type unread = {count: float, numUnread: option<string>, hasNew: bool}

let useUnreadMessageCount = () => {
  let {data} = GetUnreadCounts.useUnreadCountsQuery()
  let accepted =
    data->Nullable.toOption->Option.map(data => data.unreadAcceptedConvos)->Option.getOr(0.0)
  let request =
    data->Nullable.toOption->Option.map(data => data.unreadRequestConvos)->Option.getOr(0.0)
  if accepted > 0.0 {
    {
      count: accepted,
      numUnread: Some(
        accepted >= GetUnreadCounts.\"UNREAD_ACCEPTED_CAP"
          ? `${JsValue.toString(GetUnreadCounts.\"UNREAD_ACCEPTED_CAP" - 1.0)}+`
          : JsValue.toString(Math.min(accepted, GetUnreadCounts.\"UNREAD_ACCEPTED_CAP" - 1.0)),
      ),
      hasNew: false,
    }
  } else if request > 0.0 {
    {count: 1.0, numUnread: None, hasNew: true}
  } else {
    {count: 0.0, numUnread: None, hasNew: false}
  }
}

let findAllProfilesInQueryData = (queryClient, did) =>
  NativeControl.flatMapGenerator(
    () => {
      let entries: ConversationListCache.snapshot<Types.listData> = ReactQuery.getQueriesData(
        queryClient,
        {queryKey: [Core.rootKey]},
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
              () => page.convos->Array.asIterable,
              convo => ListConvoMembers.matchingMembers(convo.members, did),
            ),
        )
      | _ => []->Array.asIterable
      },
  )

let refetchLists = queryClient => {
  ReactQuery.invalidateQueries(queryClient, {queryKey: [Core.rootKey]})->ignore
  ReactQuery.invalidateQueries(
    queryClient,
    {queryKey: [ListConversationRequests.\"RQKEY_ROOT"]},
  )->ignore
}

type providerProps = {children: React.element}

@react.componentWithProps
let \"ListConvosProviderInner" = ({children}: providerProps) => {
  let messagesBus = ChatEventBus.useMessagesEventBus()
  let queryClient = ReactQuery.useQueryClient()
  let {currentConvoId} = CurrentConvoId.useCurrentConvoId()
  let currentDid =
    ListQueryContext.useSession().currentAccount
    ->Nullable.toOption
    ->Option.map(account => account.did)
  let refetch = React.useMemo1(
    () => Throttle.make(() => refetchLists(queryClient), 500.0, {leading: true, trailing: true}),
    [queryClient],
  )
  let invalidateUnread = React.useMemo1(
    () =>
      Throttle.make(
        () =>
          ReactQuery.invalidateQueries(
            queryClient,
            {queryKey: GetUnreadCounts.\"RQKEY_PARTIAL"},
          )->ignore,
        500.0,
        {leading: true, trailing: true},
      ),
    [queryClient],
  )
  React.useEffect6(() => {
    let ctx: ChatListLogHandler.context = {
      queryClient,
      refetch,
      invalidateUnread,
      currentConvoId,
      currentDid,
    }
    let unsubscribe = ChatEventBus.on(
      messagesBus,
      ChatListLogHandler.onEvent(ctx, _),
      {convoId: None},
    )
    Some(() => unsubscribe())
  }, (messagesBus, currentConvoId, queryClient, currentDid, refetch, invalidateUnread))
  <>{children}</>
}

module ProviderInner = {
  let make = \"ListConvosProviderInner"
}

@react.componentWithProps
let \"ListConvosProvider" = ({children}: providerProps) => {
  let hasSession = ListQueryContext.useSession()->ListQueryContext.sessionHasSession
  if hasSession {
    <ProviderInner>{children}</ProviderInner>
  } else {
    <>{children}</>
  }
}

let make = \"ListConvosProvider"
