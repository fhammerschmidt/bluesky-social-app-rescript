type props<'item> = {
  data: array<'item>,
  keyExtractor: 'item => string,
  renderItem: ('item, React.element) => React.element,
  onReorder: array<'item> => unit,
  onDragStart?: unit => unit,
  onDragEnd?: unit => unit,
  itemHeight: float,
  scrollRef?: React.ref<Nullable.t<Bindings.Reanimated.scrollView>>,
  scrollOffset?: Bindings.Reanimated.sharedValue<float>,
}

let \"SortableList": React.component<props<'item>>
let make: React.component<props<'item>>
