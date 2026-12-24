module Profile = Bindings.ProfileModeration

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

@module("#/state/queries/known-followers")
external useProfileKnownFollowersQuery: option<string> => result<knownPage> =
  "useProfileKnownFollowersQuery"

type resolvedUri = {uri: string}
type resolvedUriQuery = {data: Nullable.t<resolvedUri>, error: Nullable.t<unknown>, isLoading: bool}

@module("#/state/queries/resolve-uri")
external useResolveUriQuery: string => resolvedUriQuery = "useResolveUriQuery"

@module("#/state/queries/post-liked-by")
external useLikedByQuery: option<string> => result<likePage> = "useLikedByQuery"

@module("#/lib/hooks/useInitialNumToRender")
external useInitialNumToRender: unit => int = "useInitialNumToRender"

@module("#/lib/strings/errors") external cleanError: Nullable.t<unknown> => string = "cleanError"

@module("#/components/listNativeActions")
external refreshList: (unit => promise<unknown>, bool => unit, string) => promise<unit> =
  "refreshList"

@module("#/components/listNativeActions")
external loadNextPage: (unit => promise<unknown>, bool, string) => promise<unit> = "loadNextPage"

let combinedError = (resolveError, error) =>
  Bindings.JsValue.isTruthy(resolveError) ? resolveError : error

let flattenPages = (data, items) =>
  switch data {
  | Nullable.Value(data) =>
    switch data.pages {
    | Nullable.Value(pages) => pages->Array.flatMap(items)
    | _ => []
    }
  | _ => []
  }

@module("#/components/listNativeActions")
external refreshListWithError: (
  unit => promise<unknown>,
  bool => unit,
  string,
  [#error],
) => promise<unit> = "refreshList"

@module("#/components/listNativeActions")
external loadNextPageWithError: (
  unit => promise<unknown>,
  bool,
  string,
  [#error],
) => promise<unit> = "loadNextPage"
