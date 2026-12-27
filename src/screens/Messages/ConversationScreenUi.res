type params = {conversation: string, accept?: bool}
type props = {route: ReactNavigation.route<params>}
type target = [#navigate | #replace]
type popParams = {animation: [#pop]}

@module("#/lib/routes/navigation")
external backAction: (popParams, ReactNavigation.state, target) => ReactNavigation.action =
  "getMessagesNavigationAction"

let goBack = (navigation, target) =>
  if ReactNavigation.canGoBack(navigation) {
    ReactNavigation.goBack(navigation)
  } else {
    ReactNavigation.dispatch(
      navigation,
      backAction({animation: #pop}, ReactNavigation.getState(navigation), target),
    )
  }

type zoom = {enabled: bool}

@module("#/lib/hooks/useViewportZoomLock")
external useViewportZoomLock: zoom => unit = "useViewportZoomLock"

module ErrorView = {
  type props = {title: string, message: string, onRetry?: unit => unit, onGoBack?: unit => unit}
  @module("#/components/Error") external make: React.component<props> = "Error"
}

module MessagesList = {
  type props = {
    hasScrolled: bool,
    setHasScrolled: bool => unit,
    hasAcceptOverride: bool,
    transparentHeaderHeight: float,
    footer: React.element,
  }

  @module("#/screens/Messages/components/MessagesList")
  external make: React.component<props> = "MessagesList"
}

type conversationParams = {conversation: string}

@module("#/lib/hooks/useBottomBarOffset")
external useBottomBarOffset: unit => float = "useBottomBarOffset"

type padding = {paddingTop: float, paddingBottom: float}
@module("#/alf") @scope("atoms") external pyLg: padding = "py_lg"

module Loader = {
  type props = {size: [#xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module Button = {
  type props = {
    label: string,
    size: [#large | #small],
    color: [#primary | #secondary],
    onPress: unit => unit,
    disabled?: bool,
    style?: NativeStyle.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

type paddingBottom = {paddingBottom: float}
type bottomInset = {bottom: float}

module RequestList = {
  type props = {
    data: array<ProfileModeration.view>,
    keyExtractor: ProfileModeration.view => string,
    renderItem: NativeControls.FlatList.item<ProfileModeration.view> => React.element,
    @as("ListEmptyComponent") listEmptyComponent: option<React.element>,
    contentContainerStyle: option<paddingBottom>,
    scrollIndicatorInsets: option<bottomInset>,
    refreshing: bool,
    onEndReached: unit => unit,
    onRefresh: unit => unit,
    keyboardDismissMode: [#"on-drag"],
    sideBorders: bool,
    desktopFixedHeight: bool,
  }

  @module("#/view/com/util/List") external make: React.component<props> = "List"
}

type joinError = [#InvalidConvo | #InsufficientRole | #MemberLimitReached]
type method

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external approve: method = "approveJoinRequest"

@module("#/lexicons") @scope(("chat", "bsky", "group"))
external reject: method = "rejectJoinRequest"

@module("#/lib/xrpc-error")
external matchError: (JsPromise.reason, method) => option<joinError> = "matchXrpcError"
