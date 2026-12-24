module Style = Bindings.NativeStyle

module Button = {
  type props = {
    testID?: string,
    label: string,
    accessibilityHint?: string,
    onPress: unit => unit,
    color: [#primary | #secondary],
    size: [#small],
    variant?: [#outline | #ghost],
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module EmptyState = {
  type props = {icon: TEMPLATE.icon, iconSize?: [#"2xl"], message: string}
  @module("#/view/com/util/EmptyState") external make: React.component<props> = "EmptyState"
}

module PostFeed = {
  type props = {
    testID: string,
    enabled: bool,
    feed: string,
    pollInterval: float,
    disablePoll: bool,
    scrollElRef: ProfileSectionUi.listRef,
    onHasNew: bool => unit,
    onScrolledDownChange: bool => unit,
    renderEmptyState: unit => React.element,
    headerOffset: float,
  }

  @module("#/view/com/posts/PostFeed") external make: React.component<props> = "PostFeed"
}
