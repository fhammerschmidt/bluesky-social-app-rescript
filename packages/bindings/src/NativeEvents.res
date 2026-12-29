// The installed React Native event shapes shared by application components.
type size = {width: float, height: float}
type sizeEvent = {nativeEvent: {"layout": size}}
type layout = {x: float, y: float, width: float, height: float}
type layoutNativeEvent = {layout: layout}
type layoutEvent = {nativeEvent: layoutNativeEvent}
type focusNativeEvent = {relatedTarget: Nullable.t<unknown>}
type focusEvent = {nativeEvent: focusNativeEvent}

// RN Pressable uses MouseEvent and TargetedEvent, distinct from PointerEvent and focus-relatedTarget events.
type mouseEvent = {
  nativeEvent: {clientX: float, clientY: float, pageX: float, pageY: float, timestamp: float},
}

type targetedEvent = {nativeEvent: {target: float}}
type keyEvent = {nativeEvent: {"key": string}}
type hitSlop = {top: float, bottom: float, left: float, right: float}
// Pressable also accepts shorthand numeric and partial inset hit slop.
type insets = {top?: float, bottom?: float, left?: float, right?: float}

@unboxed
type hitSlopInput = Pixels(float) | Insets(insets)

@unboxed
type accessibilityChecked = Checked(bool) | @as("mixed") Mixed

type accessibilityState = {
  selected?: bool,
  expanded?: bool,
  disabled?: bool,
  busy?: bool,
  checked?: accessibilityChecked,
}

type accessibilityValue = {min?: float, max?: float, now?: float, text?: string}
type accessibilityActionInfo = {name: string, label?: string}
type accessibilityActionEvent = {nativeEvent: {"actionName": string}}
type accessibilityAction = {name: [#activate], label: string}

type contentOffset = {x: float, y: float}
type scrollEvent = {nativeEvent: {contentOffset: contentOffset}}

type gestureResponderEvent
@send external preventGestureDefault: gestureResponderEvent => unit = "preventDefault"

// Native and web host events exposing the same propagation API.
type propagationEvent
@send external stopPropagation: propagationEvent => unit = "stopPropagation"

// Native text layout and link press callbacks carry the actual RN event.
type textLayoutLine = {
  x: float,
  y: float,
  width: float,
  height: float,
  ascender: float,
  capHeight: float,
  descender: float,
  text: string,
  xHeight: float,
}

type textLayoutEvent = {nativeEvent: {"lines": array<textLayoutLine>}}
@unboxed type linkPressResult = | @as(undefined) Void | @as(false) False
type linkPress = gestureResponderEvent => linkPressResult
@send external stopGesturePropagation: gestureResponderEvent => unit = "stopPropagation"

@get external defaultPrevented: gestureResponderEvent => bool = "defaultPrevented"

type pointerEvent = {nativeEvent: {pointerType: string}}

@get @return(nullable)
external preventGestureDefaultMethod: gestureResponderEvent => option<unit => unit> =
  "preventDefault"

let preventGestureDefaultIfPresent = event =>
  if Option.isSome(preventGestureDefaultMethod(event)) {
    preventGestureDefault(event)
  }

@get external gestureTarget: gestureResponderEvent => unknown = "target"
@get external gestureCurrentTarget: gestureResponderEvent => unknown = "currentTarget"
let directTarget = event => gestureTarget(event) === gestureCurrentTarget(event)
