// The same native browser node is returned by RN Web's scroll handle.
type node = Dom.element
type scrollHandle
@send external getScrollableNode: scrollHandle => Nullable.t<node> = "getScrollableNode"
@val @scope("document") external activeElement: Nullable.t<node> = "activeElement"
@send external contains: (node, Nullable.t<node>) => bool = "contains"
@get external scrollLeft: node => float = "scrollLeft"
@get external scrollWidth: node => float = "scrollWidth"
@get external clientWidth: node => float = "clientWidth"
@get external tagName: node => string = "tagName"
@get external isContentEditable: node => bool = "isContentEditable"
@get external parentElement: node => Nullable.t<node> = "parentElement"
type getAttribute = string => Nullable.t<string>
@get @return(nullable) external getAttributeValue: node => option<getAttribute> = "getAttribute"

@val @scope("Reflect")
external applyAttribute: (getAttribute, node, array<string>) => Nullable.t<string> = "apply"

type keyboardEvent = {
  defaultPrevented: bool,
  metaKey: bool,
  ctrlKey: bool,
  altKey: bool,
  shiftKey: bool,
  key: string,
  target: unknown,
}

type wheelEvent = {shiftKey: bool, deltaX: float, deltaY: float}
@send external preventKeyDefault: keyboardEvent => unit = "preventDefault"

type passive = {passive: bool}

@val @scope("window")
external addWindowKeydown: (@as("keydown") _, keyboardEvent => unit) => unit = "addEventListener"

@val @scope("window")
external removeWindowKeydown: (@as("keydown") _, keyboardEvent => unit) => unit =
  "removeEventListener"

@send
external addKeydown: (node, @as("keydown") _, keyboardEvent => unit) => unit = "addEventListener"

@send
external removeKeydown: (node, @as("keydown") _, keyboardEvent => unit) => unit =
  "removeEventListener"

type simpleEvent = [#mousedown | #touchstart | #touchend | #touchcancel | #scroll]
@send external addSimpleListener: (node, simpleEvent, unit => unit) => unit = "addEventListener"

@send
external addPassiveSimpleListener: (node, simpleEvent, unit => unit, passive) => unit =
  "addEventListener"

@send
external removeSimpleListener: (node, simpleEvent, unit => unit) => unit = "removeEventListener"

@send
external addWheelListener: (node, @as("wheel") _, wheelEvent => unit, passive) => unit =
  "addEventListener"

@send
external removeWheelListener: (node, @as("wheel") _, wheelEvent => unit) => unit =
  "removeEventListener"

type cssStyle
@get external style: node => cssStyle = "style"
@set external setCursor: (cssStyle, string) => unit = "cursor"
@set external setUserSelect: (cssStyle, string) => unit = "userSelect"
@set external setTransform: (cssStyle, string) => unit = "transform"

type mouseEvent = {
  button: float,
  defaultPrevented: bool,
  target: Nullable.t<unknown>,
  pageX: float,
  timeStamp: float,
}

@send external preventMouseDefault: mouseEvent => unit = "preventDefault"
@send external stopMousePropagation: mouseEvent => unit = "stopPropagation"
@send external preventWheelDefault: wheelEvent => unit = "preventDefault"
type closest = string => Nullable.t<node>
@get @return(nullable) external closestValue: unknown => option<closest> = "closest"

@val @scope("Reflect")
external applyClosest: (closest, unknown, array<string>) => Nullable.t<node> = "apply"

type blur = unit => unit
@get @return(nullable) external blurValue: node => option<blur> = "blur"
@val @scope("Reflect") external applyBlur: (blur, node, array<unknown>) => unit = "apply"
type selection
type windowObject
type getSelection = unit => Nullable.t<selection>
@val external globalWindow: windowObject = "window"

@get @return(nullable)
external selectionValue: windowObject => option<getSelection> = "getSelection"

@val @scope("Reflect")
external applySelection: (getSelection, windowObject, array<unknown>) => Nullable.t<selection> =
  "apply"

@send external removeAllRanges: selection => unit = "removeAllRanges"

type mouseType = [#mousedown | #dragstart]
type clickOnce = {once: bool, capture?: bool}
type capture = {capture: bool}
@send external addMouseListener: (node, mouseType, mouseEvent => unit) => unit = "addEventListener"

@send
external removeMouseListener: (node, mouseType, mouseEvent => unit) => unit = "removeEventListener"

@send
external addClickListener: (node, @as("click") _, mouseEvent => unit, clickOnce) => unit =
  "addEventListener"

@send
external removeClickListener: (node, @as("click") _, mouseEvent => unit, capture) => unit =
  "removeEventListener"

@val @scope("window")
external addWindowMouseMove: (@as("mousemove") _, mouseEvent => unit) => unit = "addEventListener"

@val @scope("window")
external removeWindowMouseMove: (@as("mousemove") _, mouseEvent => unit) => unit =
  "removeEventListener"

@val @scope("window")
external addWindowMouseUp: (@as("mouseup") _, unit => unit) => unit = "addEventListener"

@val @scope("window")
external removeWindowMouseUp: (@as("mouseup") _, unit => unit) => unit = "removeEventListener"

@val @scope("document") external body: node = "body"
type focusOptions = {preventScroll: bool}
type focus = focusOptions => unit
@get @return(nullable) external focusValue: unknown => option<focus> = "focus"
@val @scope("Reflect") external applyFocus: (focus, unknown, array<focusOptions>) => unit = "apply"
type horizontalScrollOptions = {x: float, animated: bool}
@send external scrollTo: (scrollHandle, horizontalScrollOptions) => unit = "scrollTo"

@get @return(nullable) external scrollLeftOptional: node => option<float> = "scrollLeft"

type historyEntry = {lightbox: bool}
type historyState = {lightbox: option<bool>}
@val @scope("history") external pushHistoryEntry: (historyEntry, string) => unit = "pushState"

@val @scope("history")
external pushNullHistoryEntry: (@as(json`null`) _, string, string) => unit = "pushState"

@val @scope("history") external historyState: Nullable.t<historyState> = "state"
@val @scope("history") external historyBack: unit => unit = "back"

@val @scope("window")
external addPopState: (@as("popstate") _, unit => unit) => unit = "addEventListener"

@val @scope("window")
external removePopState: (@as("popstate") _, unit => unit) => unit = "removeEventListener"

@val @scope("document") external fullscreenElement: Nullable.t<node> = "fullscreenElement"

@val @scope("document")
external addFullscreenChange: (@as("fullscreenchange") _, unit => unit) => unit = "addEventListener"

@val @scope("document")
external removeFullscreenChange: (@as("fullscreenchange") _, unit => unit) => unit =
  "removeEventListener"

@val @scope("document") external exitFullscreen: unit => promise<unit> = "exitFullscreen"
@send external requestFullscreen: node => promise<unit> = "requestFullscreen"
@val @scope("window") external scrollY: float = "scrollY"

type classList
@get external classList: Dom.element => classList = "classList"
@send external addClass: (classList, string) => unit = "add"
@send external removeClass: (classList, string) => unit = "remove"
type signalOptions = {signal: Abort.signal}

@send
external addAbortKeydown: (node, @as("keydown") _, keyboardEvent => unit, signalOptions) => unit =
  "addEventListener"

@val @scope("document") external documentElement: node = "documentElement"
@set external setScrollbarGutter: (cssStyle, string) => unit = "scrollbarGutter"
@send external removeStyleProperty: (cssStyle, string) => string = "removeProperty"

@val @scope("document")
external addDocumentClick: (@as("click") _, unit => unit) => unit = "addEventListener"

@val @scope("document")
external removeDocumentClick: (@as("click") _, unit => unit) => unit = "removeEventListener"

type capturePassive = {capture: bool, passive: bool}

@val @scope("document")
external addDocumentScroll: (@as("scroll") _, unit => unit, capturePassive) => unit =
  "addEventListener"

@val @scope("document")
external removeDocumentScroll: (@as("scroll") _, unit => unit, capture) => unit =
  "removeEventListener"

@val @scope("window")
external addWindowResize: (@as("resize") _, unit => unit, passive) => unit = "addEventListener"

@val @scope("window")
external removeWindowResize: (@as("resize") _, unit => unit) => unit = "removeEventListener"

@set external setOnStorage: (windowObject, unit => unit) => unit = "onstorage"

type passiveScroll = {passive: bool}

@val @scope("window")
external addWindowScroll: (@as("scroll") _, unit => unit, passiveScroll) => unit =
  "addEventListener"

let addPassiveWindowScroll = handler => addWindowScroll(handler, {passive: true})

@val @scope("window")
external removeWindowScroll: (@as("scroll") _, unit => unit) => unit = "removeEventListener"

type windowScroll = {top: float, behavior: [#instant]}
@val @scope("window") external scrollWindowTo: windowScroll => unit = "scrollTo"

@val @scope("window") external scrollWindowToTop: {top: float} => unit = "scrollTo"

// RN Web forwards its actual DOM click fields on the gesture event, not on nativeEvent.
@get external clickMetaKey: NativeEvents.gestureResponderEvent => bool = "metaKey"
@get external clickAltKey: NativeEvents.gestureResponderEvent => bool = "altKey"
@get external clickCtrlKey: NativeEvents.gestureResponderEvent => bool = "ctrlKey"
@get external clickShiftKey: NativeEvents.gestureResponderEvent => bool = "shiftKey"
@get external clickButton: NativeEvents.gestureResponderEvent => int = "button"

@get
external clickCurrentTarget: NativeEvents.gestureResponderEvent => Nullable.t<Dom.element> =
  "currentTarget"

@get external anchorTarget: Dom.element => option<string> = "target"

@get external mouseTarget: ReactEvent.Mouse.t => node = "target"
@send @return(nullable) external closest: (node, string) => option<node> = "closest"
type mouseDispatch

@new
external makeClick: (@as("click") _, {metaKey: bool, bubbles: bool}) => mouseDispatch = "MouseEvent"

@send external dispatchMouse: (node, mouseDispatch) => bool = "dispatchEvent"

@get @return(nullable)
external clickButtonOptional: NativeEvents.gestureResponderEvent => option<int> = "button"

@send @return(nullable) external targetAttribute: (node, string) => option<string> = "getAttribute"
type nativeClick = {which: option<int>}

@get @return(nullable)
external clickNativeEvent: NativeEvents.gestureResponderEvent => option<nativeClick> = "nativeEvent"

@get @return(nullable) external clickAnchorTarget: Dom.element => option<string> = "target"

@instanceOf("KeyboardEvent") type keyboardEventInstance

@unboxed
type globalEvent =
  | Keyboard(keyboardEventInstance)
  | Other(dict<unknown>)
  | @as(undefined) NoEvent
  | @as(null) NullEvent

@val @scope("window") external globalEvent: globalEvent = "event"
@val @scope("CSS") external escapeSelector: string => string = "escape"

type scrollHistory
@val external scrollHistory: scrollHistory = "history"
@val @scope("Reflect") external historyHas: (scrollHistory, string) => bool = "has"
@set external setScrollRestoration: (scrollHistory, [#manual]) => unit = "scrollRestoration"
let hasScrollRestoration = () => historyHas(scrollHistory, "scrollRestoration")
let setManualScrollRestoration = () => setScrollRestoration(scrollHistory, #manual)
@val @scope("window") external scrollWindowXY: (float, float) => unit = "scrollTo"

type focusEvent = [#focus | #visibilitychange]
@get external addEventListenerValue: windowObject => unknown = "addEventListener"

@send
external addFocusListener: (windowObject, focusEvent, unit => unit, bool) => unit =
  "addEventListener"

@send
external removeFocusListener: (windowObject, focusEvent, unit => unit) => unit =
  "removeEventListener"

type activityEvent

type activityEventType = [
  | #keydown
  | #pointerdown
  | #click
  | #beforeinput
  | #input
  | #scroll
  | #popstate
]

type activityListenerType = [activityEventType | #focus | #visibilitychange | #pageshow]
@get external activityType: activityEvent => activityEventType = "type"
@get external isTrustedActivity: activityEvent => bool = "isTrusted"
@get external activityTarget: activityEvent => unknown = "target"
@val @scope("document") external visibilityState: [#visible | #hidden] = "visibilityState"
@val @scope("document") external documentHasFocus: unit => bool = "hasFocus"

@send
external addActivityListener: (
  windowObject,
  activityListenerType,
  activityEvent => unit,
  capturePassive,
) => unit = "addEventListener"

@send
external removeActivityListener: (
  windowObject,
  activityListenerType,
  activityEvent => unit,
  bool,
) => unit = "removeEventListener"

@val @scope("window")
external addWindowScrollDefault: (@as("scroll") _, unit => unit) => unit = "addEventListener"

// Capture Shift key transitions even while the Radix menu owns focus.
type keyboardKind = [#keydown | #keyup]

@val @scope("window")
external addWindowKeyboardCapture: (
  keyboardKind,
  keyboardEvent => unit,
  @as(json`true`) _,
) => unit = "addEventListener"

@val @scope("window")
external removeWindowKeyboardCapture: (
  keyboardKind,
  keyboardEvent => unit,
  @as(json`true`) _,
) => unit = "removeEventListener"

@val @scope("window") external alert: string => unit = "alert"
@val @scope("window") external confirm: string => bool = "confirm"
