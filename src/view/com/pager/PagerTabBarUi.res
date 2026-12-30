type props = {
  testID?: string,
  selectedPage: int,
  items: array<string>,
  onSelect?: int => unit,
  onPressSelected?: int => unit,
  dragProgress?: Reanimated.sharedValue<float>,
  dragState?: Reanimated.sharedValue<Pager.scrollState>,
  tabBarAnchor?: React.element,
}

@module("#/view/com/pager/TabBar") external make: React.component<props> = "TabBar"
