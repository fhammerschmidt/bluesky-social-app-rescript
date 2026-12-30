module Post = RescriptAtproto.PostView

type logDetails = {message: JsPromise.reason}

type item = {
  post: Post.t,
  record: RescriptAtproto.PostRecord.t<unknown>,
  moderation: ProfileModeration.decision,
}

let renderItem = ({item, index}: AppList.renderInfo<item>) =>
  <PostCard post=item.post hideTopBorder={index === 0} />

let keyExtractor = (item, _) => Post.uri(item.post)

let collectQuotes = (data, moderationOpts): array<item> =>
  switch (data, moderationOpts) {
  | (Nullable.Value(data), Some(opts)) =>
    data.ReactQuery.pages->Array.flatMap(page =>
      page.QuoteQueryCache.posts->Array.filterMap(post =>
        switch LexiconBindings.asType(LexiconBindings.feedPostRecord, Post.record(post)) {
        | Nullable.Value(record) =>
          Some({post, record, moderation: PostModeration.moderatePost(post, opts)})
        | _ => None
        }
      )
    )
  | _ => []
  }

type props = {uri: string, quoteSort: QuoteQueryCache.sort, active: bool}

@react.componentWithProps
let make = ({uri, quoteSort, active}: props) => {
  let {translate} = Lingui.useLingui()
  let initialNumToRender = ProfileListUi.useInitialNumToRender()
  let (refreshing, setRefreshing) = ReactState.useBoolState(false)
  let trackPostView = UsePostViewTracking.usePostViewTracking(#PostQuotes, Some(quoteSort))
  let pendingPostViews = React.useRef(Map.make())
  let resolved = ResolveUri.useResolveUriQuery(Nullable.make(uri))
  let resolvedUri = resolved.data->Nullable.toOption
  let resolveError = resolved.error
  let isLoadingUri = resolved.isLoading
  let results = PostQuotesQuery.usePostQuotesQuery(
    resolvedUri->Option.map(({uri}) => RescriptAtproto.AtUri.uriStringToString(uri)),
    {quoteSort, enabled: active},
  )
  let {
    data,
    isLoading: isLoadingQuotes,
    isFetched,
    isFetchingNextPage,
    hasNextPage,
    fetchNextPage,
    error,
    refetch,
  } = results
  let fetchQuotesPage = PostQuotesQuery.quotesNextPage(results)
  let moderationOpts = ModerationOptions.useModerationOpts()
  let isError = JsValue.isTruthy(resolveError) || JsValue.isTruthy(error)
  let quotes = collectQuotes(data, moderationOpts)
  React.useEffect3(() => {
    if active && Map.size(pendingPostViews.current) > 0 {
      let quoteUris = Set.make()
      for item of Array.asIterable(quotes) {
        quoteUris->Set.add(Post.uri(item.post))->ignore
      }
      for post of Map.values(pendingPostViews.current) {
        if quoteUris->Set.has(Post.uri(post)) {
          trackPostView(post, None)
        }
      }
      Map.clear(pendingPostViews.current)
    }
    None
  }, (active, quotes, trackPostView))
  let onRefresh = React.useMemo2(() =>
    NativeControl.createSelectedAwaitGuard(() => {
      setRefreshing(true)
      Some({
        start: refetch,
        onSuccess: () => setRefreshing(false),
        onFailure: reason => {
          Logger.logger.error(
            LoggerTypes.Text("Failed to refresh quotes"),
            Some(({message: reason}: logDetails)),
          )
          setRefreshing(false)
        },
      })
    })
  , (refetch, setRefreshing))
  let onEndReached = React.useMemo4(() =>
    NativeControl.createSelectedAwaitGuard(_ =>
      if isFetchingNextPage || !hasNextPage || isError {
        None
      } else {
        Some({
          start: () => PostQuotesQuery.fetchNextNonEmptyPage(fetchQuotesPage),
          onSuccess: () => (),
          onFailure: reason =>
            Logger.logger.error(
              LoggerTypes.Text("Failed to load more quotes"),
              Some(({message: reason}: logDetails)),
            ),
        })
      }
    )
  , (isFetchingNextPage, hasNextPage, isError, fetchNextPage))
  if quotes->Array.length < 1 {
    let error = if JsValue.isTruthy(resolveError) {
      JsValue.toUnknown(resolveError)
    } else {
      JsValue.toUnknown(error)
    }
    <Lists.Placeholder
      isLoading={isLoadingUri || isLoadingQuotes || (resolvedUri->Option.isSome && !isFetched)}
      isError
      emptyType=#results
      emptyTitle={Nullable.make(translate(Lingui.msgTag`No quotes yet`))}
      emptyMessage={Nullable.make(
        translate(Lingui.msgTag`Nobody has quoted this yet. Maybe you should be the first!`),
      )}
      errorMessage={Nullable.make(SettingsUtilityUi.cleanError(error))}
      sideBorders={Nullable.make(false)}
    />
  } else {
    <AppList
      data={Null.make(quotes)}
      renderItem={Null.make(renderItem)}
      keyExtractor
      refreshing
      onRefresh={() => onRefresh()->ignore}
      onEndReached={event => onEndReached(event)->ignore}
      onEndReachedThreshold=4.
      onItemSeen={(item, index) =>
        if active {
          trackPostView(item.post, index)
        } else {
          pendingPostViews.current->Map.set(Post.uri(item.post), item.post)->ignore
        }}
      listFooterComponent={Null.make(
        AppList.Accessory.element(
          <Lists.Footer
            isFetchingNextPage
            error={Nullable.make(SettingsUtilityUi.cleanError(JsValue.toUnknown(error)))}
            onRetry=fetchNextPage
            showEndMessage=true
            endMessageText={Nullable.make(translate(Lingui.msgTag`That's all, folks!`))}
          />,
        ),
      )}
      desktopFixedHeight={ViewsTypes.Fixed(true)}
      initialNumToRender
      windowSize=11.
      sideBorders=false
    />
  }
}
