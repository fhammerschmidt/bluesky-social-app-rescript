type logDetails = {message: JsPromise.reason}

let renderItem = ({item, index}: AppList.renderInfo<ProfileModeration.view>) =>
  <ProfileCard key={ProfileModeration.did(item)} profile=item noBorder={index === 0} />

let keyExtractor = (item, _) => ProfileModeration.did(item)

@react.component
let make = (~uri) => {
  let {translate} = Lingui.useLingui()
  let initialNumToRender = ProfileListUi.useInitialNumToRender()
  let (refreshing, setRefreshing) = ReactState.useBoolState(false)
  let resolved = ResolveUri.useResolveUriQuery(Nullable.make(uri))
  let {data: resolvedUri, error: resolveError, isLoading: isLoadingUri} = resolved
  let {
    data,
    isLoading: isLoadingRepostedBy,
    isFetchingNextPage,
    hasNextPage,
    fetchNextPage,
    error,
    refetch,
  } = PostRepostedByQueries.usePostRepostedByQuery(
    resolvedUri
    ->Nullable.toOption
    ->Option.map(({uri}) => RescriptAtproto.AtUri.uriStringToString(uri)),
  )
  let isError = JsValue.isTruthy(resolveError) || JsValue.isTruthy(error)
  let repostedBy = React.useMemo1(() =>
    data
    ->Nullable.toOption
    ->Option.mapOr([], data =>
      data.pages->Array.flatMap(page => page.ProfileRelationCache.repostedBy)
    )
  , [data])
  let onRefresh = React.useMemo2(() =>
    NativeControl.createSelectedAwaitGuard(() => {
      setRefreshing(true)
      Some({
        start: refetch,
        onSuccess: () => setRefreshing(false),
        onFailure: reason => {
          Logger.logger.error(
            LoggerTypes.Text("Failed to refresh reposts"),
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
          start: fetchNextPage,
          onSuccess: () => (),
          onFailure: reason =>
            Logger.logger.error(
              LoggerTypes.Text("Failed to load more reposts"),
              Some(({message: reason}: logDetails)),
            ),
        })
      }
    )
  , (isFetchingNextPage, hasNextPage, isError, fetchNextPage))
  if repostedBy->Array.length < 1 {
    let error = if JsValue.isTruthy(resolveError) {
      JsValue.toUnknown(resolveError)
    } else {
      JsValue.toUnknown(error)
    }
    <Lists.Placeholder
      isLoading={isLoadingUri || isLoadingRepostedBy}
      isError
      emptyType=#results
      emptyTitle={Nullable.make(translate(Lingui.msgTag`No reposts yet`))}
      emptyMessage={Nullable.make(
        translate(Lingui.msgTag`Nobody has reposted this yet. Maybe you should be the first!`),
      )}
      errorMessage={Nullable.make(SettingsUtilityUi.cleanError(error))}
      sideBorders={Nullable.make(false)}
    />
  } else {
    <AppList
      data={Null.make(repostedBy)}
      renderItem={Null.make(renderItem)}
      keyExtractor
      refreshing
      onRefresh={() => onRefresh()->ignore}
      onEndReached={event => onEndReached(event)->ignore}
      onEndReachedThreshold=4.
      listFooterComponent={Null.make(
        AppList.Accessory.element(
          <Lists.Footer
            isFetchingNextPage
            error={Nullable.make(SettingsUtilityUi.cleanError(JsValue.toUnknown(error)))}
            onRetry=fetchNextPage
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
