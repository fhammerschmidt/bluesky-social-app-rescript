module Style = Bindings.NativeStyle

type item = {
  list: RescriptAtproto.Graph.listView,
  listItem: Nullable.t<RescriptAtproto.Graph.listItemView>,
}

type page = {listsWithMembership: array<item>}
type data = {pages: array<page>}

type result = {
  data: Nullable.t<data>,
  isError: bool,
  isLoading: bool,
  hasNextPage: bool,
  isFetchingNextPage: bool,
  fetchNextPage: unit => promise<unknown>,
}

type query = {actor: option<string>}

@module("#/state/queries/lists-with-membership")
external useListsWithMembershipQuery: query => result = "useListsWithMembershipQuery"

type membershipResult = {uri: string}

type addOptions = {
  subject: Bindings.ProfileModeration.view,
  onSuccess: membershipResult => unit,
  onError: unknown => unit,
}

@module("#/state/queries/list-memberships")
external useAdd: addOptions => ListAddRemoveUsersDialog.mutationResult<
  ListAddRemoveUsersDialog.addArgs,
> = "useListMembershipAddMutation"

type subject = {did: string, handle: string, displayName: Nullable.t<string>}

type addOptimistic = {
  queryClient: Bindings.ReactQuery.client,
  actor: string,
  listUri: string,
  membershipUri: string,
  subject: subject,
}

type removeOptimistic = {queryClient: Bindings.ReactQuery.client, actor: string, listUri: string}

@module("#/state/queries/lists-with-membership")
external updateListMembershipOptimistically: addOptimistic => unit =
  "updateListMembershipOptimistically"

@module("#/state/queries/lists-with-membership")
external removeListMembershipOptimistically: removeOptimistic => unit =
  "removeListMembershipOptimistically"

@module("#/logger") @scope("logger") external logError: string => unit = "error"

module Loader = {
  type props = {size: [#lg | #xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module CloseButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    variant: [#ghost],
    color: [#secondary],
    size: [#small],
    shape: [#round],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module MembershipButton = {
  type props = {
    testID: string,
    label: string,
    onPress: unit => unit,
    disabled: bool,
    size: [#tiny],
    color: [#secondary | #primary_subtle],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Avatar = {
  type props = {@as("type") kind: [#list], avatar: Nullable.t<string>, size: float}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module FlatList = {
  type itemProps<'a> = {item: 'a}

  type props<'a> = {
    data: array<'a>,
    renderItem: itemProps<'a> => React.element,
    keyExtractor: 'a => string,
    onEndReached: unit => unit,
    onEndReachedThreshold: float,
    stickyHeaderIndices: option<array<int>>,
    @as("ListHeaderComponent") listHeader: React.element,
    @as("ListFooterComponent") listFooter: option<React.element>,
    @as("ListEmptyComponent") listEmpty: option<React.element>,
    webInnerContentContainerStyle: Style.t,
    style: Style.t,
  }

  @module("#/components/Dialog") external make: React.component<props<'a>> = "InnerFlatList"
}
