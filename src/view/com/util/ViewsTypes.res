module Style = NativeStyle

type centeredProps = {
  style?: Style.t,
  sideBorders?: bool,
  topBorder?: bool,
  children?: React.element,
  ref?: ReactRef.t<NativeView.node>,
}

@unboxed type desktopHeight = Fixed(bool) | Offset(float)
type row
type listMethods
type offsetOptions = {animated?: Null.t<bool>, offset: float}
type endOptions = {animated?: Null.t<bool>}
type indexOptions = {animated?: Null.t<bool>, index: int, viewOffset?: float, viewPosition?: float}

type flatHandle = {
  scrollToTop?: unit => unit,
  scrollToOffset: offsetOptions => unit,
  scrollToEnd: option<endOptions> => unit,
  scrollToIndex: indexOptions => unit,
}

type flatProps = {
  contentContainerStyle?: Style.t,
  style?: Style.t,
  contentOffset?: NativeEvents.contentOffset,
  desktopFixedHeight?: desktopHeight,
  dataSet?: NativeView.dataSet,
  data?: Null.t<array<row>>,
  children?: React.element,
  ref?: ReactRef.t<flatHandle>,
}

type scrollProps = {
  testID?: string,
  keyboardShouldPersistTaps?: [#always | #handled | #never],
  contentContainerStyle?: Style.t,
  style?: Style.t,
  children?: React.element,
  ref?: ReactRef.t<NativeView.scrollView>,
}

type viewDefaults = {ref: ReactRef.t<NativeView.node>, style: Style.t}

type flatDefaults = {
  ref: ReactRef.t<flatHandle>,
  contentContainerStyle: Style.t,
  style: Style.t,
  contentOffset: option<NativeEvents.contentOffset>,
}

type scrollDefaults = {contentContainerStyle: Style.t, ref: ReactRef.t<NativeView.scrollView>}

@module("react-native") external view: React.component<viewDefaults> = "View"

@module("react-native-reanimated") @scope("default")
external flatList: React.component<flatProps> = "FlatList"

@module("react-native-reanimated") @scope("default")
external scrollView: React.component<scrollProps> = "ScrollView"

@module("react-native-reanimated") @scope("default")
external flatRender: React.component<flatDefaults> = "FlatList"

@module("react-native-reanimated") @scope("default")
external scrollRender: React.component<scrollDefaults> = "ScrollView"

let style = value => value->Option.getOr(Style.Undefined)
