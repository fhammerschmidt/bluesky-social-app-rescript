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

type itemInfo = AppList.renderInfo<AppList.row>

type rowProps = {
  rowKey: string,
  item: AppList.row,
  index: int,
  renderItem: Nullable.t<itemInfo => React.element>,
  extraData: option<unknown>,
  onItemSeen: option<AppList.itemSeen<AppList.row>>,
  registerRowNode: (int, Nullable.t<Dom.element>) => unit,
  observeRow: option<(string, Nullable.t<Dom.element>) => unit>,
}

type placeholderProps = {height: float, text: string}
