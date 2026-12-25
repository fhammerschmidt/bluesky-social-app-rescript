module Style = Bindings.NativeStyle
module Q = ModerationInboxQueries
type routeParams = {status?: string, tab: Nullable.t<string>}
type route = {params: Nullable.t<routeParams>}
type tabParams = {tab: string}
@module("@react-navigation/native") external useRoute: unit => route = "useRoute"
type pagerRef
@send external setPage: (pagerRef, int) => unit = "setPage"

module Pager = {
  type props = {
    ref: React.ref<Null.t<pagerRef>>,
    testID: string,
    initialPage: int,
    onPageSelected: int => unit,
    renderTabBar: dict<unknown> => React.element,
    children: React.element,
  }

  @module("#/view/com/pager/Pager") external make: React.component<props> = "Pager"
}

@module("#/view/com/pager/TabBar") external tabBar: React.component<dict<unknown>> = "TabBar"

module SettingsLink = {
  type target = {screen: string}

  type props = {
    testID: string,
    to: target,
    label: string,
    size: [#small],
    variant: [#ghost],
    color: [#secondary],
    shape: [#round],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module SettingsIcon = {
  type props = {icon: TEMPLATE.icon, size: [#lg]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/components/Link")
external simpleInlineLink: React.component<dict<unknown>> = "SimpleInlineLinkText"

type renderItem<'item> = {item: 'item}

module List = {
  type props<'item> = {
    data: array<'item>,
    keyExtractor: 'item => string,
    refreshing: bool,
    onRefresh: unit => unit,
    renderItem: renderItem<'item> => React.element,
    @as("ListHeaderComponent") listHeaderComponent: option<React.element>,
    @as("ListEmptyComponent") listEmptyComponent: option<React.element>,
    contentContainerStyle: Style.t,
    @as("ListFooterComponent") listFooterComponent: React.element,
    onEndReached: unit => unit,
    onEndReachedThreshold: float,
    desktopFixedHeight: bool,
    sideBorders: bool,
  }

  @module("#/view/com/util/List") external make: React.component<props<'item>> = "List"
}

module ListFooter = {
  type props = {
    style: Style.t,
    isFetchingNextPage: bool,
    hasNextPage: bool,
    error: string,
    onRetry: unit => promise<unknown>,
  }

  @module("#/components/Lists") external make: React.component<props> = "ListFooter"
}

module EmptyState = {
  type props = {
    icon: TEMPLATE.icon,
    iconSize: [#"4xl"],
    iconColor: string,
    message: string,
    textStyle: Style.t,
    style: Style.t,
  }

  @module("#/view/com/util/EmptyState") external make: React.component<props> = "EmptyState"
}

type logError = {error: Bindings.JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logError) => unit = "error"
@get external actionId: InboxModerationTypes.action => Nullable.t<float> = "id"
@get external reportCount: Q.unreadCounts => Nullable.t<float> = "reports"
@get external subjectsCount: Q.unreadCounts => Nullable.t<float> = "subjects"
@get external statusCount: Q.unreadCounts => Nullable.t<float> = "accountStatus"
