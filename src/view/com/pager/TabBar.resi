type alignment = [#center | #left]

type props = {
  testID?: string,
  selectedPage: int,
  items: array<string>,
  unread?: array<bool>,
  align?: alignment,
  indicatorColor?: string,
  backgroundColor?: string,
  onSelect?: int => unit,
  onPressSelected?: int => unit,
  // The web implementation accepts absent drag values; native callers supply both.
  dragProgress?: Reanimated.sharedValue<float>,
  dragState?: Reanimated.sharedValue<Pager.scrollState>,
  transparent?: bool,
}

let make: React.component<props>
let \"TabBar": React.component<props>
