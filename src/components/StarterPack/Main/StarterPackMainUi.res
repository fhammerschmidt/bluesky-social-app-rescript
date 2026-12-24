module Style = Bindings.NativeStyle

let useScrollToTop = (ref, scrollElRef, headerHeight) => {
  let onScrollToTop = React.useCallback2(
    () => ProfileSectionUi.scrollToTop(scrollElRef, headerHeight),
    (scrollElRef, headerHeight),
  )
  Bindings.ReactState.useImperativeHandleEveryRenderRef(ref, () => {
    ProfileSectionUi.scrollToTop: onScrollToTop,
  })
}

module List = {
  type props<'a> = {
    data: array<'a>,
    renderItem: Bindings.NativeControls.FlatList.item<'a> => React.element,
    keyExtractor: 'a => string,
    ref: ProfileSectionUi.listRef,
    headerOffset: float,
    @as("ListFooterComponent") listFooterComponent: React.element,
    showsVerticalScrollIndicator: bool,
    desktopFixedHeight: bool,
    initialNumToRender?: int,
    refreshing?: bool,
    onRefresh?: unit => unit,
  }

  @module("#/view/com/util/List") external make: React.component<props<'a>> = "List"
}

module PostFeed = {
  type props = {
    enabled: bool,
    feed: string,
    pollInterval: float,
    scrollElRef: ProfileSectionUi.listRef,
    renderEmptyState: unit => React.element,
    headerOffset: float,
  }

  @module("#/view/com/posts/PostFeed") external make: React.component<props> = "PostFeed"
}

module EmptyState = {
  type props = {icon: EmptyStateUi.icon, iconSize: [#"2xl"], message: string}
  @module("#/view/com/util/EmptyState") external make: React.component<props> = "EmptyState"
}

module Admonition = {
  module Outer = {
    type props = {@as("type") kind: [#info], style: Style.t, children: React.element}
    @module("#/components/Admonition") external make: React.component<props> = "Outer"
  }

  module Row = {
    type props = {style: Style.t, children: React.element}
    @module("#/components/Admonition") external make: React.component<props> = "Row"
  }

  module Icon = {
    type props = {}
    @module("#/components/Admonition") external make: React.component<props> = "Icon"
  }

  type childrenProps = {children: React.element}

  module Content = {
    @module("#/components/Admonition") external make: React.component<childrenProps> = "Content"
  }

  module Text = {
    @module("#/components/Admonition") external make: React.component<childrenProps> = "Text"
  }

  module Button = {
    type props = {
      label: string,
      color: [#secondary],
      disabled: bool,
      onPress: unit => unit,
      children: React.element,
    }

    @module("#/components/Admonition") external make: React.component<props> = "Button"
  }
}
