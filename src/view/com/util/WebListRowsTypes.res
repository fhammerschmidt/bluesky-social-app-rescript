type domRef = React.ref<Nullable.t<Dom.element>>

type visibilityProps = {
  root?: Null.t<domRef>,
  topMargin?: string,
  bottomMargin?: string,
  onVisibleChange: bool => unit,
  style?: NativeStyle.t,
}

type edgeProps = {
  root?: Null.t<domRef>,
  topMargin?: string,
  bottomMargin?: string,
  containerRef: domRef,
  onVisibleChange: bool => unit,
}

type separators
type itemInfo = {item: ViewsTypes.row, index: int, separators: Null.t<separators>}

type rowProps = {
  rowKey: string,
  item: ViewsTypes.row,
  index: int,
  renderItem: Nullable.t<itemInfo => React.element>,
  extraData: unknown,
  onItemSeen: option<NativeListTypes.itemSeen>,
  registerRowNode: (int, Nullable.t<Dom.element>) => unit,
  observeRow: option<(string, Nullable.t<Dom.element>) => unit>,
}

type placeholderProps = {height: float, text: string}
