type props = {
  filter: MyListsUi.filter,
  inline?: bool,
  style?: Bindings.NativeStyle.t,
  renderItem?: (RescriptAtproto.Graph.listView, int) => React.element,
  testID?: string,
}

let make: React.component<props>
let \"MyLists": React.component<props>
