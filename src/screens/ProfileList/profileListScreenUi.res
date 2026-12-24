module Style = Bindings.NativeStyle

type preferences
type preferencesQuery = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => preferencesQuery = "usePreferencesQuery"

type listQuery = {data: Nullable.t<RescriptAtproto.Graph.listView>, error: Nullable.t<unknown>}
@module("#/state/queries/list") external useListQuery: option<string> => listQuery = "useListQuery"
@module("#/lib/strings/errors") external cleanError: unknown => string = "cleanError"
@module("#/lib/hooks/useSetTitle") external useSetTitle: string => unit = "useSetTitle"

type composerParams = {logContext: [#Fab]}
type composer = {openComposer: composerParams => unit}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

@module("#/alf") @scope("atoms") external utilScreenOuter: Style.t = "util_screen_outer"
@module("#/alf") @scope("atoms") external mxAuto: Style.t = "mx_auto"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/alf") external platform: {"web": Style.t, "native": Style.t} => Style.t = "platform"

module Content = {
  type props = {centerContent: bool, contentContainerStyle?: Style.t, children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Content"
}

module Center = {
  type props = {
    onLayout: Bindings.NativeEvents.layoutEvent => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Layout") external make: React.component<props> = "Center"
}

module Loader = {
  type props = {size: [#"2xl"]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module Header = {
  type props = {rkey: string, list: RescriptAtproto.Graph.listView, preferences: preferences}

  @module("#/screens/ProfileList/components/Header")
  external make: React.component<props> = "Header"
}

module HiderOuter = {
  type props = {modui: Bindings.ProfileModeration.ui, allowOverride: bool, children: React.element}
  @module("#/components/moderation/Hider") external make: React.component<props> = "Outer"
}

module ListHiddenScreen = {
  type props = {list: RescriptAtproto.Graph.listView, preferences: preferences}

  @module("#/screens/List/ListHiddenScreen")
  external make: React.component<props> = "ListHiddenScreen"
}

type pagerChild = {
  headerHeight: float,
  scrollElRef: ProfileSectionUi.listRef,
  isFocused: bool,
}

type pagerProps = {
  items: array<string>,
  isHeaderReady: bool,
  renderHeader: unit => React.element,
  onCurrentPageSelected: int => unit,
  children: array<pagerChild => React.element>,
}

@module("#/view/com/pager/PagerWithHeader")
external pager: React.component<pagerProps> = "PagerWithHeader"

module Fab = {
  type props = {
    testID: string,
    onPress: unit => unit,
    icon: React.element,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
  }

  @module("#/view/com/util/fab/FAB") external make: React.component<props> = "FAB"
}
