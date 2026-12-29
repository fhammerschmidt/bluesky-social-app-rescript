type handle = {setPage: int => unit}
type scrollState = [#idle | #dragging | #settling]

type tabBarInput = {
  selectedPage: int,
  onSelect?: int => unit,
  tabBarAnchor?: React.element,
  dragProgress: Reanimated.sharedValue<float>,
  dragState: Reanimated.sharedValue<scrollState>,
}

type props = {
  ref?: ReactRef.t<handle>,
  initialPage?: int,
  renderTabBar: tabBarInput => React.element,
  onTabPressed?: int => unit,
  onPageSelected?: int => unit,
  onPageScrollStateChanged?: scrollState => unit,
  testID?: string,
  children?: React.element,
}

let make: React.component<props>
let \"Pager": React.component<props>
