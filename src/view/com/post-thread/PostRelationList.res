// The likes and repost lists differ in their page entries and copy, but share
// resolution/pagination UI. Preserve the actual SDK items and profile refs.
type relation = Likes | Reposts
type logDetails = {message: JsPromise.reason}

type selected<'item> = {
  items: array<'item>,
  initialNumToRender: int,
  refreshing: bool,
  onRefresh: unit => promise<unit>,
  onEndReached: AppList.reachedEnd => promise<unit>,
  isError: bool,
}

let resolvedUri = (query: ReactQuery.observedQueryResult<ResolveUri.resolvedUri>) =>
  query.data->Nullable.toOption->Option.map(({uri}) => RescriptAtproto.AtUri.uriStringToString(uri))

let useRelationList = (
  relation,
  resolved: ReactQuery.observedQueryResult<ResolveUri.resolvedUri>,
  results: ReactQuery.infiniteQueryResult<'page>,
  project,
): selected<'item> => {
  let initialNumToRender = ProfileListUi.useInitialNumToRender()
  let (refreshing, setRefreshing) = ReactState.useBoolState(false)
  let {data, isFetchingNextPage, hasNextPage, fetchNextPage, error, refetch} = results
  let isError = JsValue.isTruthy(resolved.error) || JsValue.isTruthy(error)
  let items = React.useMemo2(
    () => data->Nullable.toOption->Option.mapOr([], data => data.pages->Array.flatMap(project)),
    (data, project),
  )
  let onRefresh = React.useMemo3(() =>
    NativeControl.createSelectedAwaitGuard(() => {
      setRefreshing(true)
      Some({
        start: refetch,
        onSuccess: () => setRefreshing(false),
        onFailure: reason => {
          let message = switch relation {
          | Likes => "Failed to refresh likes"
          | Reposts => "Failed to refresh reposts"
          }
          Logger.logger.error(LoggerTypes.Text(message), Some(({message: reason}: logDetails)))
          setRefreshing(false)
        },
      })
    })
  , (refetch, setRefreshing, relation))
  let onEndReached = React.useMemo5(() =>
    NativeControl.createSelectedAwaitGuard(_ =>
      if isFetchingNextPage || !hasNextPage || isError {
        None
      } else {
        Some({
          start: fetchNextPage,
          onSuccess: () => (),
          onFailure: reason => {
            let message = switch relation {
            | Likes => "Failed to load more likes"
            | Reposts => "Failed to load more reposts"
            }
            Logger.logger.error(LoggerTypes.Text(message), Some(({message: reason}: logDetails)))
          },
        })
      }
    )
  , (isFetchingNextPage, hasNextPage, isError, fetchNextPage, relation))
  {items, initialNumToRender, refreshing, onRefresh, onEndReached, isError}
}

let render = (
  relation,
  resolved: ReactQuery.observedQueryResult<ResolveUri.resolvedUri>,
  results: ReactQuery.infiniteQueryResult<'page>,
  state: selected<'item>,
  renderItem,
  keyExtractor,
  translate,
) =>
  if state.items->Array.length < 1 {
    let (title, message, topBorder) = switch relation {
    | Likes => (
        translate(Lingui.msgTag`No likes yet`),
        translate(Lingui.msgTag`Nobody has liked this yet. Maybe you should be the first!`),
        Some(false),
      )
    | Reposts => (
        translate(Lingui.msgTag`No reposts yet`),
        translate(Lingui.msgTag`Nobody has reposted this yet. Maybe you should be the first!`),
        None,
      )
    }
    let error = if JsValue.isTruthy(resolved.error) {
      JsValue.toUnknown(resolved.error)
    } else {
      JsValue.toUnknown(results.error)
    }
    <Lists.Placeholder
      isLoading={resolved.isLoading || results.isLoading}
      isError=state.isError
      emptyType=#results
      emptyTitle={Nullable.make(title)}
      emptyMessage={Nullable.make(message)}
      errorMessage={Nullable.make(SettingsUtilityUi.cleanError(error))}
      sideBorders={Nullable.make(false)}
      ?topBorder
    />
  } else {
    <AppList
      data={Null.make(state.items)}
      renderItem={Null.make(renderItem)}
      keyExtractor
      refreshing=state.refreshing
      onRefresh={() => state.onRefresh()->ignore}
      onEndReached={event => state.onEndReached(event)->ignore}
      onEndReachedThreshold=4.
      listFooterComponent={Null.make(
        AppList.Accessory.element(
          <Lists.Footer
            isFetchingNextPage=results.isFetchingNextPage
            error={Nullable.make(SettingsUtilityUi.cleanError(JsValue.toUnknown(results.error)))}
            onRetry=results.fetchNextPage
          />,
        ),
      )}
      desktopFixedHeight={ViewsTypes.Fixed(true)}
      initialNumToRender=state.initialNumToRender
      windowSize=11.
      sideBorders=false
    />
  }
