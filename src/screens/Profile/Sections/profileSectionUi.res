module Style = Bindings.NativeStyle

type listRef = React.ref<Nullable.t<AddMembersFlowUi.listMethods>>
type sectionRef = {scrollToTop: unit => unit}
type tagSetter = Null.t<float> => unit

@module("#/lib/hooks/useInitialNumToRender")
external useAdjustedInitialNumToRender: {"screenHeightOffset": float} => int =
  "useInitialNumToRender"

@module("#/view/com/util/listNativeTag")
external findListNativeTag: AddMembersFlowUi.listMethods => Null.t<float> = "findListNativeTag"

@module("#/alf") external iosNumber: float => option<float> = "ios"
@module("#/alf") @scope("atoms") external py4xl: Style.t = "py_4xl"
@module("#/alf") @scope("atoms") external py5xl: Style.t = "py_5xl"
@module("#/alf") @scope(("tokens", "borderRadius")) external radiusMd: float = "md"

@module("#/state/queries/post-feed")
external feedKey: string => Bindings.ReactQuery.queryKey = "RQKEY"

@module("#/state/queries/util")
external truncateAndInvalidate: (
  Bindings.ReactQuery.client,
  Bindings.ReactQuery.queryKey,
) => promise<unit> = "truncateAndInvalidate"

let scrollToTop = (scrollElRef: listRef, headerHeight) =>
  switch scrollElRef.current {
  | Nullable.Value(list) =>
    list->AddMembersFlowUi.scrollToOffset({
      animated: ProfileFollowListUi.isNative,
      offset: -.headerHeight,
    })
  | _ => ()
  }

let useScrollTag = (isFocused, scrollElRef: listRef, setScrollViewTag: tagSetter) =>
  React.useEffect3(() => {
    if ProfileFollowListUi.isNative && isFocused {
      switch scrollElRef.current {
      | Nullable.Value(list) => setScrollViewTag(findListNativeTag(list))
      | _ => ()
      }
    }
    None
  }, (isFocused, scrollElRef, setScrollViewTag))

// Keep the full app-owned empty-state button/icon and post-feed ref objects intact.
type emptyStateButton = EmptyStateUi.button<RescriptUi.gestureEvent => unit>
type postFeedHandle = {refreshFeed: unit => promise<unit>}
type postFeedRef = Bindings.ReactRef.t<postFeedHandle>

type emptyStateProps = {
  style: Style.t,
  icon: EmptyStateUi.icon,
  iconSize: [#"3xl"],
  message: string,
  button: option<emptyStateButton>,
}

module EmptyState = {
  @module("#/view/com/util/EmptyState")
  external make: React.component<emptyStateProps> = "EmptyState"
}

type postFeedProps = {
  testID: string,
  enabled: bool,
  feed: string,
  scrollElRef: listRef,
  onHasNew: bool => unit,
  onScrolledDownChange: bool => unit,
  renderEmptyState: unit => React.element,
  headerOffset: float,
  progressViewOffset: option<float>,
  renderEndOfFeed: option<unit => React.element>,
  ignoreFilterFor: option<string>,
  initialNumToRender: option<int>,
  isVideoFeed: bool,
  ref: postFeedRef,
}

module PostFeed = {
  @module("#/view/com/posts/PostFeed") external make: React.component<postFeedProps> = "PostFeed"
}

module LoadLatestBtn = {
  type props = {onPress: unit => unit, label: string, showIndicator: bool}

  @module("#/view/com/util/load-latest/LoadLatestBtn")
  external make: React.component<props> = "LoadLatestBtn"
}

// SDK-owned label objects retain the complete runtime object when forwarded to preferences.
@get external labelValues: UseLabelInfo.labeler => {"labelValues": array<string>} = "policies"

@module("@bsky/sdk/moderation")
external interpretLabelValueDefinitions: UseLabelInfo.labeler => array<UseLabelInfo.definition> =
  "interpretLabelValueDefinitions"

@get external configurable: UseLabelInfo.definition => bool = "configurable"
@send external errorString: unknown => string = "toString"

module LabelerLabelPreference = {
  type props = {
    disabled: option<bool>,
    labelDefinition: UseLabelInfo.definition,
    labelerDid: string,
  }

  @module("#/components/moderation/LabelPreference")
  external make: React.component<props> = "LabelerLabelPreference"
}

module LabelList = {
  type props = {
    ref: listRef,
    data: array<UseLabelInfo.definition>,
    renderItem: ProfileListUi.item<UseLabelInfo.definition> => React.element,
    keyExtractor: UseLabelInfo.definition => string,
    contentContainerStyle: Style.t,
    headerOffset: float,
    progressViewOffset: option<float>,
    @as("ListHeaderComponent") listHeaderComponent: React.element,
    @as("ListFooterComponent") listFooterComponent: React.element,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

module Divider = {
  type props = {style?: Style.t}
  @module("#/components/Divider") external make: React.component<props> = "Divider"
}

@get
external labelCreatorViewer: UseLabelInfo.creator => Nullable.t<Bindings.ProfileModeration.viewer> =
  "viewer"
