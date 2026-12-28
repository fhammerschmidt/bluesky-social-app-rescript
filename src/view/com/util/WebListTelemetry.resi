type props = {
  containerRef: React.ref<Nullable.t<Dom.element>>,
  enabled: bool,
  itemCount: int,
  rowNodesRef: React.ref<Map.t<int, Dom.element>>,
}

let create: (~startedAt: float, ~sampled: bool) => props => unit
