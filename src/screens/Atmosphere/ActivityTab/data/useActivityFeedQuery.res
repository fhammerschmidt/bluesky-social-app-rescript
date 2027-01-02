module Context = ActivityQueryContext
module Types = ActivityRowTypes
module Query = ReactQuery.SelectedInfinite
type page = {timeline: Context.timeline, recommendations?: Context.recommendations}
type rawData = {pages: array<page>, pageParams: array<option<string>>}

type data = {
  pages: array<array<Types.feedRow>>,
  pageParams: array<option<string>>,
  recommendations: option<Context.selectedRecommendations>,
  livestreams: array<AtmosphereContent.content>,
}

let useActivityFeedQueryRoot = "useActivityFeedQuery"

let interstitials: array<Types.interstitial> = [
  {key: "featuredApps", kind: #featuredApps},
  {key: "recommendedPublications", kind: #recommendedPublications},
]

let toPageActivityRows = (
  page: page,
  {moderationOpts, applyProfileShadow}: Context.selection,
  pageIndex,
) =>
  Rows.toActivityRows(
    MapProfiles.mapTimelinePageProfiles(page.timeline :> Rows.timelinePage, applyProfileShadow),
    pageIndex,
    moderationOpts,
  )

let toRecommendedItems = (
  recommendations: Context.recommendations,
  {moderationOpts, applyProfileShadow}: Context.selection,
  _index,
) => {
  let seen = Set.make()
  recommendations.items->Array.filterMap(({view, ?feedContext}) => {
    let? Some(content) = Rows.toViewContent(MapProfiles.mapViewProfiles(view, applyProfileShadow))
    let uri = Types.contentUri(content)
    if Set.has(seen, uri) {
      None
    } else {
      switch content {
      | AtmosphereContent.Livestream(_) => None
      | _ =>
        let profile = Context.associatedProfiles(content)->AtmosphereContent.getAssociatedProfile
        let moderation = Rows.moderateActivity(content, profile, moderationOpts, None)
        if AtmosphereModeration.isModerationHidden(moderation) {
          None
        } else {
          Set.add(seen, uri)->ignore
          Some({
            Types.content,
            moderation,
            reqId: Context.recId(recommendations)->Option.getOr(""),
            ?feedContext,
          })
        }
      }
    }
  })
}

let getLivestreams = (rows: array<Types.row>, _args, _index) => {
  let seen = Set.make()
  rows->Array.filterMap(row =>
    switch row {
    | Types.Card({content: AtmosphereContent.Livestream({view}) as content, moderation})
      if !ProfileModeration.blur(moderation) && Context.isLive(view) =>
      let uri = Types.contentUri(content)
      if Set.has(seen, uri) {
        None
      } else {
        Set.add(seen, uri)->ignore
        Some(content)
      }
    | _ => None
    }
  )
}

let useActivityFeedQuery = () => {
  let client = ListQueryContext.useAppviewClient()
  let {currentAccount} = ListQueryContext.useSession()
  let viewer = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let (
    contentLanguages,
    acceptLanguage,
    userInterests,
    moderationOpts,
    applyProfileShadow,
  ) = Context.useInputs()
  let cachedActivityRows = PageCache.usePageCache(toPageActivityRows)
  let cachedRecommendedItems = PageCache.usePageCache(toRecommendedItems)
  let cachedLivestreams = PageCache.usePageCache(getLivestreams)
  // The cache key is the identity of every selection argument, not only its values.
  let selectArgs = React.useMemo2(
    () =>
      moderationOpts->Option.map(moderationOpts => {Context.moderationOpts, applyProfileShadow}),
    (moderationOpts, applyProfileShadow),
  )
  let fetchRecommendations = signal => {
    let params: Context.recommendationParams = if Array.length(contentLanguages) > 0 {
      {limit: 50, langs: contentLanguages}
    } else {
      {limit: 50}
    }
    RescriptAtproto.Client.callWithSignalAndHeaders(
      client,
      Context.getRecommendedActivity,
      params,
      {signal: Some(signal), headers: Context.headers(userInterests, acceptLanguage)},
    )
  }
  Query.useSelectedInfiniteQuery({
    queryKey: StructuredQueryKey.createQueryKey(
      useActivityFeedQueryRoot,
      {Context.viewer, acceptLanguage, userInterests},
      None,
    ),
    enabled: JsValue.isTruthy(viewer) && JsValue.isTruthy(moderationOpts),
    queryFn: async context => {
      let pageParam = context.ReactQuery.pageParam
      let signal = ReactQuery.pageParamSignal(context)
      let timelineRequest = RescriptAtproto.Client.callWithSignal(
        client,
        Context.getTimeline,
        {cursor: pageParam},
        {signal: signal},
      )
      if JsValue.isTruthy(pageParam) {
        {timeline: await timelineRequest}
      } else {
        let (timeline, recommendations) = await Promise.all2((
          timelineRequest,
          JsPromise.catchToOption(fetchRecommendations(signal), _ => ()),
        ))
        {timeline, ?recommendations}
      }
    },
    initialPageParam: None,
    getNextPageParam: page => page.timeline.cursor,
    staleTime: QueryTiming.fifteenSeconds,
    select: React.useCallback4((data: rawData): data =>
      switch selectArgs {
      | None => {pages: [], pageParams: [], recommendations: None, livestreams: []}
      | Some(args) =>
        let recommendations = data.pages->Array.get(0)->Option.flatMap(page => page.recommendations)
        let recommendedItems =
          recommendations->Option.mapOr([], recs => cachedRecommendedItems(recs, args, None))
        let activityPages = Array.mapWithIndex(data.pages, (page, pageIndex) =>
          cachedActivityRows(page, args, Some(pageIndex))
        )
        let livestreams =
          activityPages->Array.get(0)->Option.mapOr([], rows => cachedLivestreams(rows, args, None))
        let mixed = Mix.mixActivityFeed({
          interstitials,
          activityPages: activityPages->Array.map(rows =>
            rows->Array.filter(
              row =>
                switch row {
                | Types.Card({content: AtmosphereContent.Livestream(_)}) => false
                | _ => true
                },
            )
          ),
          recommendations: recommendedItems,
          isLastPage: !JsValue.isTruthy(
            data.pages->JsArray.at(-1)->Option.flatMap(page => page.timeline.cursor),
          ),
          random: Mix.seededRandom(
            recommendations->Option.flatMap(Context.recId)->Option.getOr(""),
          ),
        })
        {
          pages: mixed.pages,
          pageParams: data.pageParams,
          recommendations: recommendations->Option.map(recs => {
            Context.items: mixed.recommendedItems,
            recIdStr: recs.recIdStr,
            feedUri: recs.feedUri,
            feedDid: recs.feedDid,
          }),
          livestreams,
        }
      }
    , (selectArgs, cachedActivityRows, cachedRecommendedItems, cachedLivestreams)),
  })
}

let walkPage = (page: page, did) =>
  NativeControl.flatMapGenerator(
    () => Array.asIterable([#timeline, #recommendations]),
    phase =>
      switch phase {
      | #timeline =>
        MapProfiles.findProfiles(did, map =>
          MapProfiles.mapTimelinePageProfiles(page.timeline :> Rows.timelinePage, map)
        )->Array.asIterable
      | #recommendations =>
        NativeControl.flatMapGenerator(
          () => page.recommendations->Option.mapOr([], recs => recs.items)->Array.asIterable,
          item =>
            MapProfiles.findProfiles(did, map =>
              MapProfiles.mapViewProfiles(item.Context.view, map)
            )->Array.asIterable,
        )
      },
  )

let findAllProfilesInQueryData = (queryClient, did) =>
  NativeControl.generate(() =>
    NativeControl.flatMapGenerator(
      () => {
        let entries: array<(ReactQuery.queryKey, Nullable.t<rawData>)> =
          queryClient->ReactQuery.getQueriesData({queryKey: [useActivityFeedQueryRoot]})
        entries->Array.asIterable
      },
      ((_, data)) =>
        switch data {
        | Nullable.Value(data) =>
          NativeControl.flatMapGenerator(
            () => Array.asIterable(data.pages),
            page => walkPage(page, did),
          )
        | _ => []->Array.asIterable
        },
    )
  )
