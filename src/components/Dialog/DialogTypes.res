type popover = [#always | #adaptive | #never]

type nativeSnapPoint =
  | @as(0) Hidden
  | @as(1) Partial
  | @as(2) Full

@module("@bsky.app/bottom-sheet/src/BottomSheet.types") @scope("BottomSheetSnapPoint")
external hiddenSnapPoint: nativeSnapPoint = "Hidden"

type sourceEvent = {target?: unknown}

type openOptions = {
  index?: float,
  sourceViewTag?: float,
  currentTarget?: unknown,
  target?: unknown,
  nativeEvent?: sourceEvent,
}

type controlRef = {
  @as("open") open_: option<openOptions> => unit,
  close: option<unit => unit> => unit,
}

type control = {...controlRef, id: string, ref: React.ref<Nullable.t<controlRef>>, isOpen?: bool}

// Programmatic calls have no argument. A controller forwards its exact
// options separately, including one undefined argument.
@send external openControl: control => unit = "open"
@send external closeControl: control => unit = "close"

type context = {
  close: option<unit => unit> => unit,
  isNativeDialog: bool,
  availableWidth: option<float>,
  presentationBottomOffset: float,
  isNativePopover: bool,
  nativeSnapPoint: nativeSnapPoint,
  disableDrag: bool,
  preventDismiss: bool,
  setDisableDrag: ReactState.BoolUpdate.update => unit,
  isWithinDialog: bool,
  isHeightConstrained: bool,
  setContentScrollViewTag: option<float> => unit,
}

// Native gesture events carry the optional dialog opening event fields.
external eventOptions: NativeEvents.gestureResponderEvent => option<openOptions> = "%identity"

@get external openFromGesture: control => NativeEvents.gestureResponderEvent => unit = "open"
