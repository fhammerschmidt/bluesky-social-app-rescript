type scrollRef = React.ref<Nullable.t<Bindings.Reanimated.scrollView>>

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
