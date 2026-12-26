module Types = GroupedNotificationTypes
module Queries = GroupedNotificationQueries
module Select = GroupedNotificationSelect

@module("#/state/queries") @scope("STALE") external infinity: float = "INFINITY"

type groupInput = {notificationId: string, group: Types.actorGroup}

type actorPages = ReactQuery.infiniteData<GroupActors.groupActorsPage>

type actorsResult = {
  actors: array<Types.profile>,
  hasMore: bool,
  isFetching: bool,
  fetchNextPage: unit => promise<ReactQuery.pagedFetchResult<actorPages>>,
}

type actorsResponse = {profiles: array<Types.profile>}
type actorsParams = {actors: array<string>}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external getProfiles: RescriptAtproto.Client.method<actorsParams, actorsResponse> = "getProfiles"

@get external rawProfiles: actorsResponse => array<Types.profile> = "profiles"

let useGroupActorsQuery =
  @directive("'use no memo'") (input: groupInput): actorsResult => {
    let notificationId = input.notificationId
    let group = input.group
    let client = ListQueryContext.useAppviewClient()
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let unresolvedDids = GroupActors.getUnresolvedActorDids(group)
    let query: ReactQuery.pagedInfiniteQueryResult<
      ReactQuery.infiniteData<GroupActors.groupActorsPage>,
    > = ReactQuery.usePagedInfiniteQuery({
      enabled: false,
      staleTime: infinity,
      queryKey: Queries.createGroupActorsQueryKey({notificationId: notificationId}),
      queryFn: async input => {
        let pageParam = input->ReactQuery.inputPageParam->Nullable.getUnsafe
        let response = await RescriptAtproto.Client.call(client, getProfiles, {actors: pageParam})
        GroupActors.createGroupActorsPage(pageParam, rawProfiles(response))
      },
      initialPageParam: Nullable.make(GroupActors.getNextActorDids(unresolvedDids, [])),
      getNextPageParam: (_lastPage, pages) => {
        let dids = GroupActors.getNextActorDids(unresolvedDids, pages)
        JsArray.rawLength(dids) > 0.0 ? Nullable.make(dids) : Nullable.undefined
      },
    })
    let data = ReactQuery.pagedData(query)
    let isFetching = ReactQuery.pagedIsFetching(query)
    let fetchNextPage = ReactQuery.pagedFetchNextPage(query)
    let pages = switch data {
    | Nullable.Value(data) =>
      switch ReactQuery.infinitePages(data)->Nullable.make {
      | Nullable.Value(pages) => pages
      | _ => []
      }
    | _ => []
    }
    let actors = GroupActors.selectLoadedActors(pages, unresolvedDids, moderationOpts)
    let hasMore = JsArray.rawLength(GroupActors.getNextActorDids(unresolvedDids, pages)) > 0.0
    React.useMemo4(
      () => {actors, hasMore, isFetching, fetchNextPage},
      (fetchNextPage, isFetching, actors, hasMore),
    )
  }

type input = {
  feed: Types.feed,
  enabled?: bool,
  seenAt?: Date.t,
}

@get external rawNotifications: Select.loadedPage => array<Types.notificationView> = "notifications"
@get external rawCursor: Select.loadedPage => option<string> = "cursor"
@get external rawPages: Select.data => array<Select.loadedPage> = "pages"

@module("#/state/queries/util")
external useAutoPagination: (
  ReactQuery.pagedInfiniteQueryResult<Select.data>,
  float,
  float,
) => unit = "useAutoPagination"

let getNextPageParam = (_lastPage: Select.loadedPage, pages: array<Select.loadedPage>) =>
  Cursor.getNextCursorFrom(pages, rawNotifications, rawCursor)->Nullable.fromOption

@get external rawSeenAt: input => Nullable.t<Date.t> = "seenAt"

let pagesForCount = (query: ReactQuery.pagedInfiniteQueryResult<Select.data>) =>
  switch ReactQuery.pagedData(query) {
  | Nullable.Value(data) => Nullable.make(rawPages(data))
  | _ => Nullable.undefined
  }

// React Compiler's original dependency comparison is strict equality: invalid
// dates invalidate on every render, while signed zero compares equal.
@unboxed
type seenAtDependency = Absent | Time(float) | Invalid(dict<unit>)

let seenAtDependency = seenAtMs =>
  switch seenAtMs {
  | Some(ms) if Float.isNaN(ms) => Invalid(dict{})
  | Some(ms) => Time(ms + 0.0)
  | None => Absent
  }

let useGroupedNotificationsQuery =
  @directive("'use no memo'") (input: input) => {
    let feed = input.feed
    let enabled = input.enabled->Option.getOr(true)
    let seenAt = rawSeenAt(input)
    let client = ListQueryContext.useAppviewClient()
    let currentAccount = ListQueryContext.useSession().currentAccount
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let hiddenReplyUris = ThreadgateHiddenReplies.useThreadgateHiddenReplyUris().uris
    let viewerDid = switch currentAccount {
    | Nullable.Value(account) => Nullable.make(account.did)
    | _ => Nullable.undefined
    }
    let seenAtMs = React.useMemo1(() =>
      switch seenAt {
      | Nullable.Value(date) => Some(Date.getTime(date))
      | _ => None
      }
    , [seenAt])
    let isEnabled = enabled && JsValue.isTruthy(moderationOpts)
    let key = React.useMemo1(() => Queries.createGroupedNotificationsQueryKey({feed: feed}), [feed])
    let options = ReactState.useMemo8(() => {
      ReactQuery.enabled: isEnabled,
      staleTime: infinity,
      queryKey: key,
      queryFn: input => Queries.loadGroupedNotificationsPage(client, feed, viewerDid, input),
      initialPageParam: Nullable.undefined,
      getNextPageParam,
      select: data => Select.selectNotifications(data, {moderationOpts, hiddenReplyUris, seenAtMs}),
    }, (
      client,
      feed,
      hiddenReplyUris,
      moderationOpts,
      seenAtDependency(seenAtMs),
      isEnabled,
      key,
      viewerDid,
    ))
    let query: ReactQuery.pagedInfiniteQueryResult<Select.data> = ReactQuery.usePagedInfiniteQuery(
      options,
    )
    let pages = pagesForCount(query)
    let itemCount = React.useMemo1(() =>
      switch ReactQuery.pagedData(query) {
      | Nullable.Value(data) =>
        let count = JsArray.reduce(
          rawPages(data),
          (count, page) => count + JsArray.rawLength(rawNotifications(page)),
          0.0,
        )
        switch Nullable.make(count) {
        | Nullable.Value(count) => count
        | _ => 0.0
        }
      | _ => 0.0
      }
    , [pages])
    useAutoPagination(query, itemCount, Queries.pageSize)
    query
  }
