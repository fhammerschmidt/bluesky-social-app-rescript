type placeholder = {key: string, height: float, text: string}
type placeholders = {before: array<placeholder>, after: array<placeholder>}
type scrollRoot = Null.t<React.ref<Nullable.t<Dom.element>>>

type args = {
  enabled: bool,
  keys: array<string>,
  initialNumToRender?: int,
  scrollRootRef: scrollRoot,
  isActive: bool,
}

type result = {
  start: int,
  end: int,
  topSpacerHeight: float,
  bottomSpacerHeight: float,
  placeholders: option<placeholders>,
  markerRef: React.ref<Nullable.t<Dom.element>>,
  observeRow: option<(string, Nullable.t<Dom.element>) => unit>,
  getScrollOffsetForIndex: int => Null.t<float>,
}

let useListVirtualizer: args => result
