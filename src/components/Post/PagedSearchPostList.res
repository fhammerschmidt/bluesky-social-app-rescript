module Post = RescriptAtproto.PostView

type source = [#Topic | #Hashtag]

@module("#/lib/hooks/usePostViewTracking")
external usePostViewTracking: source => AppList.itemSeen<Post.t> = "usePostViewTracking"

type state = {
  posts: array<Post.t>,
  refreshing: bool,
  onRefresh: unit => promise<unit>,
  onEndReached: AppList.reachedEnd => unit,
  trackPostView: AppList.itemSeen<Post.t>,
  initialNumToRender: int,
}

let keyExtractor = (post, index) => `${Post.uri(post)}-${Int.toString(index)}`

let usePagedSearchPostList = (
  results: ReactQuery.infiniteQueryResult<SearchPostsV2.page>,
  source,
): state => {
  let initialNumToRender = ProfileListUi.useInitialNumToRender()
  let (refreshing, setRefreshing) = ReactState.useBoolState(false)
  let trackPostView = usePostViewTracking(source)
  let {data, isFetchingNextPage, error, refetch, fetchNextPage, hasNextPage} = results
  let posts = React.useMemo1(() =>
    data
    ->Nullable.toOption
    ->Option.mapOr([], data => data.pages->Array.flatMap(page => page.posts))
  , [data])
  let onRefresh = React.useCallback1(async () => {
    setRefreshing(true)
    let _ = await refetch()
    setRefreshing(false)
  }, [refetch])
  let onEndReached = React.useCallback4(_ => {
    if !isFetchingNextPage && hasNextPage && !JsValue.isTruthy(error) {
      fetchNextPage()->ignore
    }
  }, (isFetchingNextPage, hasNextPage, error, fetchNextPage))
  {posts, refreshing, onRefresh, onEndReached, trackPostView, initialNumToRender}
}

let render = (
  state: state,
  results: ReactQuery.infiniteQueryResult<SearchPostsV2.page>,
  renderItem,
  emptyMessage,
) =>
  if state.posts->Array.length < 1 {
    <Lists.Placeholder
      isLoading={results.isLoading || !results.isFetched}
      isError=results.isError
      onRetry=results.refetch
      emptyType=#results
      emptyMessage={Nullable.make(emptyMessage())}
    />
  } else {
    <AppList
      data={Null.make(state.posts)}
      renderItem={Null.make(renderItem)}
      keyExtractor
      refreshing=state.refreshing
      onRefresh={() => state.onRefresh()->ignore}
      onEndReached=state.onEndReached
      onEndReachedThreshold=4.
      onItemSeen=state.trackPostView
      desktopFixedHeight={ViewsTypes.Fixed(true)}
      listFooterComponent={Null.make(
        AppList.Accessory.element(
          <Lists.Footer
            isFetchingNextPage=results.isFetchingNextPage
            error={Nullable.make(SettingsUtilityUi.cleanError(JsValue.toUnknown(results.error)))}
            onRetry=results.fetchNextPage
          />,
        ),
      )}
      initialNumToRender=state.initialNumToRender
      windowSize=11.
    />
  }
