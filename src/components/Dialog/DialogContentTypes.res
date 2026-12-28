module Style = NativeStyle

type innerProps = {
  ref?: ReactRef.t<NativeView.scrollView>,
  children?: React.element,
  style?: Style.t,
  label?: string,
  accessibilityLabelledBy?: string,
  accessibilityDescribedBy?: string,
  testID?: string,
  scrollEnabled?: bool,
  keyboardDismissMode?: [#none | #"on-drag" | #interactive],
  showsVerticalScrollIndicator?: bool,
  contentContainerStyle?: Style.t,
  header?: React.element,
  footer?: React.element,
}

type listMethods
type item<'a> = {item: 'a, index: int}
type inset = {top?: float, bottom?: float, left?: float, right?: float}

type flatProps<'a> = {
  ref?: ReactRef.t<listMethods>,
  data?: array<'a>,
  renderItem?: item<'a> => React.element,
  keyExtractor?: ('a, int) => string,
  style?: Style.t,
  contentContainerStyle?: Style.t,
  label?: string,
  headerOffset?: float,
  footer?: React.element,
  webInnerStyle?: Style.t,
  webInnerContentContainerStyle?: Style.t,
  @as("ListHeaderComponent") listHeaderComponent?: React.element,
  @as("ListFooterComponent") listFooterComponent?: React.element,
  @as("ListEmptyComponent") listEmptyComponent?: React.element,
  stickyHeaderIndices?: array<int>,
  scrollIndicatorInsets?: inset,
  keyboardDismissMode?: [#none | #"on-drag" | #interactive],
  onEndReached?: unit => unit,
  onEndReachedThreshold?: float,
  refreshing?: bool,
  onRefresh?: unit => unit,
  scrollEnabled?: bool,
  showsVerticalScrollIndicator?: bool,
  testID?: string,
}

type footerProps = {
  children: React.element,
  onLayout?: NativeEvents.layoutEvent => unit,
  border?: bool,
}

type handleProps = {difference?: bool, fill?: string}
type emptyProps = {}

let child = children => children->Option.getOr(ReactElements.undefined)
let style = style => style->Option.getOr(Style.Undefined)
let whenStyle = (flag, style) => flag ? style : Style.False

@send external closeContext: DialogTypes.context => unit = "close"
