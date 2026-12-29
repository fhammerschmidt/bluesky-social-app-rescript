module Query = ReactQuery.SelectedInfinite

type recordView = {uri: string, view: unknown}
type page = {items: array<recordView>, cursor: option<int>}
type rawData = {pages: array<page>, pageParams: array<int>}

type item = {
  uri: string,
  content: option<AtmosphereContent.content>,
  moderation?: ProfileModeration.ui,
}

type data = {pages: array<array<item>>, pageParams: array<int>}
type requestedRecord = {uri: string}
type request = {records: array<requestedRecord>}
type response = {views: array<{view: unknown}>}
type keyArgs = {viewer: option<string>, uris: array<string>}

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getRecordViews: RescriptAtproto.Client.method<request, response> =
  "getAtmosphereRecordViews"

@module("#/state/queries") @scope(("STALE", "MINUTES"))
external oneMinute: float = "ONE"

let root = "useActivityListQuery"
let maxUrisPerRequest = 25

let fetchActivityListPage = async (client, uris, start) => {
  let end = start + maxUrisPerRequest
  let records = uris->Array.slice(~start, ~end)
  if records->Array.length === 0 {
    {items: [], cursor: None}
  } else {
    let {views} = await RescriptAtproto.Client.call(
      client,
      getRecordViews,
      {records: records->Array.map(uri => {uri: uri})},
    )
    {
      items: records->Array.mapWithIndex((uri, index) => {
        let view = views[index]->Option.mapOr(JsValue.toUnknown(None), record => record.view)
        {uri, view}
      }),
      cursor: end < Array.length(uris) ? Some(end) : None,
    }
  }
}

let toItems = (
  page: page,
  {ActivityQueryContext.moderationOpts: moderationOpts, applyProfileShadow},
  _index,
) =>
  page.items->Array.filterMap(({uri, view}) =>
    switch Rows.toViewContent(MapProfiles.mapViewProfiles(view, applyProfileShadow)) {
    | None => Some({uri, content: None})
    | Some(AtmosphereContent.Livestream(_)) => None
    | Some(content) =>
      let moderation = Rows.moderateActivity(content, None, moderationOpts, None)
      if AtmosphereModeration.isModerationHidden(moderation) {
        None
      } else {
        Some({uri, content: Some(content), moderation})
      }
    }
  )

let useActivityListQuery = uris => {
  let client = ListQueryContext.useAppviewClient()
  let {currentAccount} = ListQueryContext.useSession()
  let viewer = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let moderationOpts = ListQueryContext.useModerationOptsOption()
  let applyProfileShadow = ActivityQueryContext.useApplyProfileShadow()
  let cachedItems = PageCache.usePageCache(toItems)
  let selectArgs = React.useMemo2(() =>
    moderationOpts->Option.map(moderationOpts => {
      ActivityQueryContext.moderationOpts,
      applyProfileShadow,
    })
  , (moderationOpts, applyProfileShadow))
  Query.useSelectedInfiniteQuery({
    queryKey: StructuredQueryKey.createQueryKey(root, {viewer, uris}, None),
    enabled: JsValue.isTruthy(viewer) && JsValue.isTruthy(moderationOpts),
    queryFn: context =>
      fetchActivityListPage(client, uris, context.ReactQuery.pageParam->Option.getOr(0)),
    initialPageParam: Some(0),
    getNextPageParam: page => page.cursor,
    staleTime: oneMinute,
    select: React.useCallback2((data: rawData): data => {
      pageParams: data.pageParams,
      pages: selectArgs->Option.mapOr([], args =>
        data.pages->Array.map(page => cachedItems(page, args, None))
      ),
    }, (selectArgs, cachedItems)),
  })
}

let findAllProfilesInQueryData = (queryClient, did) =>
  NativeControl.generate(() =>
    NativeControl.flatMapGenerator(
      () => {
        let entries: array<(ReactQuery.queryKey, Nullable.t<rawData>)> =
          queryClient->ReactQuery.getQueriesData({queryKey: [root]})
        entries->Array.asIterable
      },
      ((_, data)) =>
        switch data {
        | Nullable.Value(data) =>
          NativeControl.flatMapGenerator(
            () => Array.asIterable(data.pages),
            page =>
              NativeControl.flatMapGenerator(
                () => Array.asIterable(page.items),
                item =>
                  MapProfiles.findProfiles(did, map =>
                    MapProfiles.mapViewProfiles(item.view, map)
                  )->Array.asIterable,
              ),
          )
        | _ => []->Array.asIterable
        },
    )
  )
