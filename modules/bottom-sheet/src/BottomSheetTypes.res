type nativeState = [#closed | #closing | #"open" | #opening]
type popoverMode = [#always | #adaptive | #never]
type snapPoint = | @as(0) Hidden | @as(1) Partial | @as(2) Full

type presentationSize = {
  width: float,
  height: float,
  isPopover: bool,
  safeAreaInsets: {top: float, right: float, bottom: float, left: float},
  bottomOffset: float,
}

type stateEvent = {nativeEvent: {state: nativeState}}
type sizeEvent = {nativeEvent: presentationSize}
type snapEvent = {nativeEvent: {snapPoint: snapPoint}}
type dismissEvent = {nativeEvent: dict<unknown>}

@unboxed type color = Text(string) | NativeColor(dict<unknown>)

type handle = {present: unit => unit, dismiss: unit => unit}

type props = {
  children: React.element,
  cornerRadius?: float,
  preventDismiss?: bool,
  preventExpansion?: bool,
  backgroundColor?: color,
  containerBackgroundColor?: color,
  colorScheme?: [#light | #dark],
  disableDrag?: bool,
  sourceViewTag?: float,
  popover?: popoverMode,
  popoverWidth?: float,
  fullHeight?: bool,
  minHeight?: float,
  maxHeight?: float,
  contentScrollViewTag?: float,
  onAttemptDismiss?: dismissEvent => unit,
  onSnapPointChange?: snapEvent => unit,
  onStateChange?: stateEvent => unit,
  onPresentationSizeChange?: sizeEvent => unit,
  ref?: Bindings.ReactRef.t<handle>,
}

// The original TS numeric enum has both name-to-value and value-to-name entries.
@unboxed type enumValue = Index(int) | Name(string)

let \"BottomSheetSnapPoint" = dict{
  "0": Name("Hidden"),
  "1": Name("Partial"),
  "2": Name("Full"),
  "Hidden": Index(0),
  "Partial": Index(1),
  "Full": Index(2),
}

type statics = {dismissAll: unit => promise<unit>}

@val @scope("Object")
external withStatics: (React.component<props>, statics) => React.component<props> = "assign"
