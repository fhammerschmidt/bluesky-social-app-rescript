module Root = {
  type props = SegmentedControl.rootProps
  let make = SegmentedControl.\"Root"
}

module Item = {
  type props = SegmentedControl.itemProps
  let make = SegmentedControl.\"Item"
}

module ItemText = {
  type props = SegmentedControl.itemTextProps
  let make = SegmentedControl.\"ItemText"
}

module ItemIcon = {
  type props = SegmentedControl.itemIconProps
  let make = SegmentedControl.\"ItemIcon"
}
