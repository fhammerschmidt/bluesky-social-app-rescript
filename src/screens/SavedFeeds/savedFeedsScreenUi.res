type scrollRef = React.ref<Nullable.t<Bindings.Reanimated.scrollView>>

module SortableList = {
  type props = {
    data: array<RescriptAtproto.SavedFeed.t>,
    keyExtractor: RescriptAtproto.SavedFeed.t => string,
    itemHeight: float,
    scrollRef: scrollRef,
    scrollOffset: Bindings.Reanimated.sharedValue<float>,
    onDragStart: unit => unit,
    onDragEnd: unit => unit,
    onReorder: array<RescriptAtproto.SavedFeed.t> => unit,
    renderItem: (RescriptAtproto.SavedFeed.t, React.element) => React.element,
  }

  @module("#/components/DraggableList") external make: React.component<props> = "SortableList"
}

module Content = {
  type props = {children: array<React.element>}
  @module("#/components/Layout") external make: React.component<props> = "Content"
}

module ScrollableContent = {
  type props = {ref: scrollRef, scrollEnabled: bool, children: array<React.element>}
  @module("#/components/Layout") external make: React.component<props> = "Content"
}

module SaveButton = {
  type props = {
    testID: string,
    size: [#small],
    color: [#primary | #secondary],
    onPress: unit => promise<unit>,
    label: string,
    disabled: bool,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"
