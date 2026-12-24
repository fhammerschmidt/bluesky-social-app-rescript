module Style = Bindings.NativeStyle

type pack = StarterPackCardUi.pack
type page = {starterPacks: array<pack>}
type data = {pages: array<page>}
type queryOptions = {did: string, enabled: option<bool>}

type query = {
  data: Nullable.t<data>,
  refetch: unit => promise<unknown>,
  isError: bool,
  hasNextPage: bool,
  isFetchingNextPage: bool,
  fetchNextPage: unit => promise<unknown>,
}

@module("#/state/queries/actor-starter-packs")
external useActorStarterPacksQuery: queryOptions => query = "useActorStarterPacksQuery"

@module("#/lib/hooks/useBottomBarOffset")
external useBottomBarOffset: float => float = "useBottomBarOffset"

type media = {isTabletOrDesktop: bool}

@module("#/lib/hooks/useWebMediaQueries")
external useWebMediaQueries: unit => media = "useWebMediaQueries"

type createdPack = {uri: string, cid: string}
type generateOptions = {onSuccess: createdPack => unit, onError: JsError.t => unit}
type generation = {mutate: unit => unit}

@module("#/lib/generate-starterpack")
external useGenerateStarterPackMutation: generateOptions => generation =
  "useGenerateStarterPackMutation"

module EmptyState = {
  type props = {
    icon: option<EmptyStateUi.icon>,
    iconSize: [#"3xl"],
    message: string,
    button: option<ProfileSectionUi.emptyStateButton>,
  }

  @module("#/view/com/util/EmptyState") external make: React.component<props> = "EmptyState"
}

module Button = {
  type props = {
    label: string,
    variant: [#solid | #ghost],
    color: [#primary | #secondary],
    size: [#small],
    disabled?: bool,
    onPress: unit => unit,
    style: Style.t,
    hoverStyle?: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon, position: [#right]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module Loader = {
  type props = {size: [#md]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module Gradient = {
  type props = {style: Style.t, children: React.element}

  @module("#/components/LinearGradientBackground")
  external make: React.component<props> = "LinearGradientBackground"
}

type noProps = {}
type containerStyle = {minHeight: float, paddingBottom: float}

module List = {
  type props = {
    testID: option<string>,
    ref: ProfileSectionUi.listRef,
    data: option<array<pack>>,
    renderItem: Bindings.NativeControls.FlatList.item<pack> => React.element,
    keyExtractor: pack => string,
    refreshing: bool,
    headerOffset: float,
    progressViewOffset: option<float>,
    contentContainerStyle: containerStyle,
    removeClippedSubviews: bool,
    desktopFixedHeight: bool,
    onEndReached: unit => unit,
    onRefresh: unit => unit,
    @as("ListEmptyComponent") listEmptyComponent: option<React.component<FeedCardSkeleton.props>>,
    @as("ListFooterComponent") listFooterComponent: option<React.component<noProps>>,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}
