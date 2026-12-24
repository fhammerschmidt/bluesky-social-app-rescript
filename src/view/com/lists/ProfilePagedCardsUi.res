module Style = Bindings.NativeStyle

type options = {enabled: option<bool>}
type pageData<'page> = {pages: array<'page>}

type query<'page> = {
  data: Nullable.t<pageData<'page>>,
  isPending: bool,
  isFetchingNextPage: bool,
  hasNextPage: bool,
  fetchNextPage: unit => promise<unknown>,
  isError: bool,
  error: Nullable.t<unknown>,
  refetch: unit => promise<unknown>,
}

type listsPage = {lists: array<RescriptAtproto.Graph.listView>}
type feedsPage = {feeds: array<RescriptAtproto.FeedView.t>}

@module("#/state/queries/profile-lists")
external useProfileListsQuery: (string, options) => query<listsPage> = "useProfileListsQuery"

@module("#/state/queries/profile-lists") external listsKey: string => array<string> = "RQKEY"

@module("#/state/queries/profile-feedgens")
external useProfileFeedgensQuery: (string, options) => query<feedsPage> = "useProfileFeedgensQuery"

@module("#/state/queries/profile-feedgens") external feedsKey: string => array<string> = "RQKEY"

module EmptyState = {
  type props = {
    style?: Style.t,
    icon: TEMPLATE.icon,
    message: string,
    textStyle: Style.t,
    button: option<Lists.emptyStateButton>,
  }

  @module("#/view/com/util/EmptyState") external make: React.component<props> = "EmptyState"
}

module Skeleton = {
  type props = {}

  @module("#/components/FeedCardSkeleton")
  external make: React.component<props> = "FeedCardListSkeleton"
}

module FeedCard = {
  type props = {view: RescriptAtproto.FeedView.t}
  @module("#/components/FeedCard") external make: React.component<props> = "Default"
}

type containerStyle = {minHeight: float}

module List = {
  type props<'a> = {
    testID: option<string>,
    ref: ProfileSectionUi.listRef,
    data: array<'a>,
    keyExtractor: 'a => string,
    renderItem: Bindings.NativeControls.FlatList.item<'a> => React.element,
    @as("ListFooterComponent") listFooter: unit => React.element,
    refreshing: bool,
    onRefresh: unit => promise<unit>,
    headerOffset: float,
    progressViewOffset: option<float>,
    removeClippedSubviews: bool,
    desktopFixedHeight: bool,
    onEndReached: unit => promise<unit>,
    contentContainerStyle: containerStyle,
  }

  @module("#/view/com/util/List") external make: React.component<props<'a>> = "List"
}
