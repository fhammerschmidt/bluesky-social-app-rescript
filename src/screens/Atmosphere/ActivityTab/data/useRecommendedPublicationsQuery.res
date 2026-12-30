module Context = ActivityQueryContext
let root = "useRecommendedPublicationsQuery"

let useRecommendedPublicationsQuery = () => {
  let client = ListQueryContext.useAppviewClient()
  let (
    contentLanguages,
    acceptLanguage,
    userInterests,
    moderationOpts,
    applyProfileShadow,
  ) = Context.useInputs()
  ReactQuery.useSelectedRetrySignalQuery({
    queryKey: StructuredQueryKey.createQueryKey(
      root,
      {Context.did: RescriptAtproto.Client.did(client), acceptLanguage, userInterests},
      None,
    ),
    enabled: JsValue.isTruthy(moderationOpts),
    retry: 1,
    staleTime: QueryTiming.fifteenSeconds,
    queryFn: ({signal}) => {
      let params: Context.publicationParams = if Array.length(contentLanguages) > 0 {
        {kind: #publications, limit: 5, langs: contentLanguages}
      } else {
        {kind: #publications, limit: 5}
      }
      RescriptAtproto.Client.callWithSignalAndHeaders(
        client,
        Context.getRecommendedPublications,
        params,
        {signal: Some(signal), headers: Context.headers(userInterests, acceptLanguage)},
      )
    },
    select: data => {
      let seen = Set.make()
      let items = moderationOpts->Option.mapOr([], opts => {
        data.Context.items->Array.filterMap(({view, ?feedContext}) =>
          switch LexiconBindings.asType(AtmosphereContent.publicationSchema, view) {
          | Nullable.Value(view) =>
            let mapped = MapProfiles.mapViewProfiles(JsValue.toUnknown(view), applyProfileShadow)
            switch LexiconBindings.asType(AtmosphereContent.publicationSchema, mapped) {
            | Nullable.Value(mapped) =>
              let content = AtmosphereContent.Publication({view: mapped})
              let decision = AtmosphereModeration.moderateAtmosphereContent(content, opts)
              let moderation = ProfileModeration.mergeUi([
                Some(ProfileModeration.ui(decision, "contentList")),
                Some(ProfileModeration.ui(decision, "contentView")),
                Some(ProfileModeration.ui(decision, "contentMedia")),
              ])
              let uri = ActivityContentFields.publicationUri(view)
              if (
                Set.has(seen, uri) ||
                AtmosphereModeration.isModerationHidden(moderation) ||
                ProfileModeration.blur(moderation)
              ) {
                None
              } else {
                Set.add(seen, uri)->ignore
                Some({ActivityRowTypes.content, moderation, reqId: data.recIdStr, ?feedContext})
              }
            | _ => None
            }
          | _ => None
          }
        )
      })
      {Context.items, recIdStr: data.recIdStr, feedUri: data.feedUri, feedDid: data.feedDid}
    },
  })
}

let findAllProfilesInQueryData = (queryClient, did) =>
  NativeControl.generate(() =>
    NativeControl.flatMapGenerator(
      () => {
        let entries: array<(ReactQuery.queryKey, Nullable.t<Context.recommendations>)> =
          queryClient->ReactQuery.getQueriesData({queryKey: [root]})
        entries->Array.asIterable
      },
      ((_, data)) =>
        switch data {
        | Nullable.Value(data) =>
          NativeControl.flatMapGenerator(
            () => Array.asIterable(data.items),
            ({Context.view: view}) =>
              MapProfiles.findProfiles(did, map =>
                MapProfiles.mapViewProfiles(view, map)
              )->Array.asIterable,
          )
        | _ => []->Array.asIterable
        },
    )
  )
