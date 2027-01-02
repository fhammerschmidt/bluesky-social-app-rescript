module Profile = ProfileModeration

type item<'a> = {item: 'a, index: int}

type listProps<'a, 'refresh, 'end> = {
  data: array<'a>,
  renderItem: item<'a> => React.element,
  keyExtractor: 'a => string,
  refreshing: bool,
  onRefresh: unit => 'refresh,
  onEndReached: unit => 'end,
  onEndReachedThreshold: float,
  @as("ListFooterComponent") listFooterComponent: React.element,
  @as("ListHeaderComponent") listHeaderComponent?: React.element,
  onItemSeen?: 'a => unit,
  desktopFixedHeight?: bool,
  initialNumToRender: int,
  windowSize: int,
  sideBorders: bool,
}

module List = {
  @module("#/view/com/util/List")
  external make: React.component<listProps<'a, 'refresh, 'end>> = "List"
}

type pageData<'page> = {pages: Nullable.t<array<'page>>}

type result<'page> = {
  data: Nullable.t<pageData<'page>>,
  isLoading: bool,
  isFetchingNextPage: bool,
  hasNextPage: bool,
  fetchNextPage: unit => promise<unknown>,
  error: Nullable.t<unknown>,
  refetch: unit => promise<unknown>,
}

type knownPage = {followers: array<Profile.view>}
type like = {actor: Profile.view}
type likePage = {likes: array<like>}

@module("#/state/queries/KnownFollowersQueries")
external useProfileKnownFollowersQuery: option<string> => result<knownPage> =
  "useProfileKnownFollowersQuery"

type resolvedUri = {uri: string}
type resolvedUriQuery = {data: Nullable.t<resolvedUri>, error: Nullable.t<unknown>, isLoading: bool}

@module("#/state/queries/resolveUri")
external useResolveUriQuery: string => resolvedUriQuery = "useResolveUriQuery"

@module("#/state/queries/PostLikedByQueries")
external useLikedByQuery: option<string> => result<likePage> = "useLikedByQuery"

@module("#/lib/hooks/useInitialNumToRender")
external useInitialNumToRender: unit => int = "useInitialNumToRender"

@module("#/lib/strings/errors") external cleanError: Nullable.t<unknown> => string = "cleanError"

let logListError = (message, errorKey, reason) => {
  let reason = JsValue.toUnknown(reason)
  let details = switch errorKey {
  | #message => dict{"message": reason}
  | #error => dict{"error": reason}
  }
  Logger.logger.error(LoggerTypes.Text(message), Some(details))
}

let refreshListWithError = (refetch, setRefreshing, message, errorKey) =>
  NativeControl.createSelectedAwaitGuardAfter(() => {
    setRefreshing(true)
    Some({
      start: () => refetch(),
      onSuccess: () => (),
      onFailure: reason => logListError(message, errorKey, reason),
      after: () => setRefreshing(false),
    })
  })()

let loadNextPageWithError = (fetchNextPage, skip, message, errorKey) =>
  NativeControl.createSelectedAwaitGuard(() =>
    if skip {
      None
    } else {
      Some({
        start: () => fetchNextPage(),
        onSuccess: () => (),
        onFailure: reason => logListError(message, errorKey, reason),
      })
    }
  )()

let refreshList = (refetch, setRefreshing, message) =>
  refreshListWithError(refetch, setRefreshing, message, #message)

let loadNextPage = (fetchNextPage, skip, message) =>
  loadNextPageWithError(fetchNextPage, skip, message, #message)

let combinedError = (resolveError, error) => JsValue.isTruthy(resolveError) ? resolveError : error

let flattenPages = (data, items) =>
  switch data {
  | Nullable.Value(data) =>
    switch data.pages {
    | Nullable.Value(pages) => pages->Array.flatMap(items)
    | _ => []
    }
  | _ => []
  }
