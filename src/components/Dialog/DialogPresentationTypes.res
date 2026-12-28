type sheetHandle
type snapEvent = {nativeEvent: {snapPoint: DialogTypes.nativeSnapPoint}}
type sheetState = [#closed | #closing | #"open" | #opening]
type stateEvent = {nativeEvent: {state: sheetState}}

type presentation = {
  width: float,
  height: float,
  isPopover: bool,
  safeAreaInsets: NativeSafeArea.insets,
  bottomOffset: float,
}

type sizeEvent = {nativeEvent: presentation}

type nativeOptions = {
  cornerRadius?: float,
  preventDismiss?: bool,
  preventExpansion?: bool,
  backgroundColor?: string,
  containerBackgroundColor?: string,
  colorScheme?: [#light | #dark],
  disableDrag?: bool,
  sourceViewTag?: float,
  popover?: DialogTypes.popover,
  popoverWidth?: float,
  fullHeight?: bool,
  minHeight?: float,
  maxHeight?: float,
  contentScrollViewTag?: float,
  onAttemptDismiss?: unknown => unit,
  onSnapPointChange?: snapEvent => unit,
  onStateChange?: stateEvent => unit,
  onPresentationSizeChange?: sizeEvent => unit,
}

type webOptions = {
  alignCenter?: bool,
  onBackgroundPress?: NativeEvents.gestureResponderEvent => unit,
}

type outerProps = {
  control: DialogTypes.control,
  onOpen?: unit => unit,
  onClose?: unit => unit,
  preventDismiss?: bool,
  nativeOptions?: nativeOptions,
  webOptions?: webOptions,
  testID?: string,
  children?: React.element,
}

let childrenOrNull = children => children->Option.getOr(ReactElements.undefined)
let whenStyle = (flag, style) => flag ? style : NativeStyle.False

module ContextProvider = {
  let make = React.Context.provider(DialogContext.context)
}

@module("#/logger") @scope("logger") external logCloseError: JsPromise.reason => unit = "error"

@module("#/logger") @scope("logger")
external logWebError: (string, {message: unknown}) => unit = "error"

@get external target: NativeEvents.gestureResponderEvent => unknown = "target"
@get external pointerTarget: NativeEvents.pointerEvent => unknown = "target"
