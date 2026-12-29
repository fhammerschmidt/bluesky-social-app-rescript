type t
type pageSelection = {position: int}
type pageSelectedEvent = {nativeEvent: pageSelection}

type props = {
  ref?: React.ref<Null.t<t>>,
  style: NativeStyle.t,
  initialPage: int,
  onPageSelected: pageSelectedEvent => unit,
  scrollEnabled?: bool,
  overdrag?: bool,
  onPageScrollStateChanged?: {"nativeEvent": {"pageScrollState": string}} => unit,
  children: React.element,
}

@module("react-native-pager-view") external make: React.component<props> = "default"
@send external setPage: (t, int) => unit = "setPage"

// Native event stream used by Reanimated's direct event handler, not a JS
// NativeSyntheticEvent wrapper. A pager emits one of three event shapes.
type event
@get external eventName: event => string = "eventName"
@get external offset: event => float = "offset"
@get external position: event => int = "position"
@get external pageScrollState: event => [#idle | #dragging | #settling] = "pageScrollState"
type eventHandler

@module("react-native-reanimated")
external useEvent: (event => unit, array<string>, bool) => eventHandler = "useEvent"

type animatedProps = {
  ref: React.ref<Null.t<t>>,
  testID?: string,
  style: NativeStyle.t,
  initialPage: int,
  scrollEnabled?: bool,
  onLayout: option<NativeEvents.sizeEvent => unit>,
  onPageScroll: eventHandler,
  children: React.element,
}

@module("react-native-pager-view")
external animatedSource: React.component<animatedProps> = "default"

// Native worklet dependency analysis receives the complete handlers object.
type eventHandlers = {
  onPageScroll: event => unit,
  onPageScrollStateChanged: event => unit,
  onPageSelected: event => unit,
}

type handlerState = {doDependenciesDiffer: bool}
@module("react-native-reanimated") external useHandler: eventHandlers => handlerState = "useHandler"
