type haptics

type props = {
  showLists: bool,
  numberOfListsSelected: float,
  lists: Nullable.t<array<RescriptAtproto.Graph.listView>>,
  isListsPending: bool,
  isListsError: bool,
  translate: Lingui.descriptor => string,
  haptics: haptics,
  setShowLists: (bool => bool) => unit,
}

let make: React.component<props>
