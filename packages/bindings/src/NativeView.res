// Typed bindings for the app's pinned RN0.88 runtime. Keep separate signatures
// where required/optional props or property evaluation order differ.
module E = NativeEvents
type node

// React Native Web dataSet values are forwarded directly to native views.
@unboxed type dataValue = Text(string) | Number(float) | Boolean(bool) | @as(undefined) Undefined
type dataSet = dict<dataValue>
type anchorRef = Null.t<node> => unit

@module("react-native") @return(nullable)
external findNodeHandle: node => option<float> = "findNodeHandle"

type props = {
  @as("aria-label") ariaLabel?: string,
  ref?: Nullable.t<node> => unit,
  role?: [#group | #navigation | #main | #dialog],
  @as("aria-modal") ariaModal?: bool,
  onPointerEnter?: E.pointerEvent => unit,
  onPointerLeave?: unit => unit,
  style?: NativeStyle.t,
  children?: React.element,
  testID?: string,
  pointerEvents?: [#none | #"box-none" | #auto],
  accessible?: bool,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityRole?: [#progressbar | #tablist],
  accessibilityState?: E.accessibilityState,
  accessibilityElementsHidden?: bool,
  importantForAccessibility?: [#auto | #yes | #no | #"no-hide-descendants"],
  onLayout?: E.sizeEvent => unit,
}

@module("react-native") external make: React.component<props> = "View"

// Existing open prop-spread boundaries (e.g. host render props) retain their
// native object shape rather than narrowing unknown fields.
@module("react-native") external raw: React.component<dict<unknown>> = "View"

module Layout = {
  type props = {onLayout: E.sizeEvent => unit, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module StyledLayout = {
  type props = {style: NativeStyle.t, onLayout: E.sizeEvent => unit, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module LayoutWithStyle = {
  type props = {onLayout: E.sizeEvent => unit, style: NativeStyle.t, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module Styled = {
  type props = {
    testID?: string,
    @as("aria-hidden") ariaHidden?: bool,
    accessibilityRole?: [#tablist],
    pointerEvents?: [#auto | #none | #"box-none"],
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module AriaHidden = {
  type props = {
    style: NativeStyle.t,
    @as("aria-hidden") ariaHidden: bool,
    testID?: string,
    children?: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module Measured = {
  type props = {
    ref: Nullable.t<node> => unit,
    collapsable: bool,
    style: NativeStyle.t,
    renderToHardwareTextureAndroid: bool,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module Anchor = {
  type props = {collapsable: bool, ref: option<anchorRef>, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module Interactive = {
  type props = {
    testID?: string,
    onMouseEnter?: unit => unit,
    onMouseLeave?: unit => unit,
    onFocus?: E.focusEvent => unit,
    onBlur?: unit => unit,
    onPointerEnter?: unit => unit,
    onPointerLeave?: unit => unit,
    style: NativeStyle.t,
    ref?: React.ref<Null.t<unknown>>,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module AccessibilityActions = {
  type props = {
    accessible: bool,
    accessibilityActions: array<E.accessibilityAction>,
    onAccessibilityAction: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module Tooltip = {
  type props = {
    accessible?: bool,
    accessibilityLabel?: string,
    accessibilityHint?: string,
    dataSet: option<{"tooltip": string}>,
    style?: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module Collapsable = {
  type props = {collapsable: bool, style?: NativeStyle.t, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module ModalContainer = {
  type props = {
    style: NativeStyle.t,
    @as("aria-modal") ariaModal: bool,
    accessibilityViewIsModal: bool,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

// Native layout measurement and the same host ref's optional web method.
type layoutMeasurement = (float, float, float, float) => unit
@send external measureLayout: (node, node, layoutMeasurement) => unit = "measureLayout"

type scrollIntoViewOptions = {behavior: [#smooth], block: [#center | #end]}
type scrollIntoViewMethod

@get @return(nullable)
external scrollIntoViewMethod: node => option<scrollIntoViewMethod> = "scrollIntoView"

@send
external callScrollIntoView: (scrollIntoViewMethod, node, scrollIntoViewOptions) => unit = "call"

module RefView = {
  type props = {
    ref: React.ref<Null.t<node>>,
    style: NativeStyle.t,
    pointerEvents?: [#auto | #none | #"box-none"],
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

type scrollView
type scrollEnd = {animated: bool}
@send external scrollToEnd: (scrollView, scrollEnd) => unit = "scrollToEnd"

@val external requestAnimationFrame: (unit => unit) => float = "requestAnimationFrame"

module AnchorLayout = {
  type props = {
    collapsable: bool,
    ref?: anchorRef,
    onLayout?: unit => unit,
    style?: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module RefLayout = {
  type props = {
    pointerEvents?: [#"box-none"],
    ref: React.ref<Nullable.t<node>>,
    onLayout: E.sizeEvent => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

@send external getBoundingClientRect: node => E.size = "getBoundingClientRect"

type scrollPosition = {x: float, animated: bool}
@send external scrollToX: (scrollView, scrollPosition) => unit = "scrollTo"
@val external cancelAnimationFrame: float => unit = "cancelAnimationFrame"

module DetailedLayout = {
  type props = {onLayout: E.layoutEvent => unit, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

@send external measureInWindow: (node, layoutMeasurement) => unit = "measureInWindow"

type verticalScrollPosition = {y: float, animated: bool}
@send external scrollToY: (scrollView, verticalScrollPosition) => unit = "scrollTo"

module DialogRole = {
  type props = {
    accessible?: bool,
    style?: NativeStyle.t,
    role: [#dialog],
    @as("aria-role") ariaRole: [#dialog],
    @as("aria-label") ariaLabel: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module Dialog = {
  type props = {
    @as("aria-modal") ariaModal: bool,
    role: [#dialog],
    @as("aria-role") ariaRole: [#dialog],
    @as("aria-label") ariaLabel: string,
    accessibilityLabel: string,
    accessibilityHint: string,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module LayoutScroll = {
  type indicatorInsets = {bottom: float}
  type dataSet = {@as("stable-gutters") stableGutters: int}

  type props = {
    ref: React.ref<Nullable.t<scrollView>>,
    onScroll: unit => unit,
    scrollEventThrottle: float,
    style: NativeStyle.t,
    contentContainerStyle: NativeStyle.t,
    showsVerticalScrollIndicator: bool,
    scrollIndicatorInsets: indicatorInsets,
    dataSet: dataSet,
    centerContent: bool,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "ScrollView"
}

module RadioGroup = {
  type props = {
    accessibilityRole: [#radiogroup],
    accessibilityLabel: string,
    accessibilityHint: string,
    collapsable: bool,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module ReorderHandle = {
  type action = {name: [#moveUp | #moveDown], label: string}
  type actionEvent = {nativeEvent: {"actionName": string}}

  type props = {
    testID: string,
    accessible: bool,
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityActions: array<action>,
    onAccessibilityAction: actionEvent => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module RefChildren = {
  type props = {ref: React.ref<Null.t<node>>, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module AccessibleImage = {
  type props = {
    accessible: bool,
    accessibilityRole: [#image],
    accessibilityLabel: string,
    accessibilityHint: string,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module AriaGroup = {
  type props = {
    role: [#group],
    @as("aria-label") label: string,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module Labeled = {
  type props = {
    style: NativeStyle.t,
    accessibilityLabel: option<string>,
    accessibilityHint: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module AccessibilityView = {
  type props = {
    accessible: bool,
    pointerEvents?: [#none],
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module PageDots = {
  type props = {
    testID: string,
    accessible: bool,
    accessibilityRole: [#group | #text],
    accessibilityLabel: string,
    accessibilityHint: string,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

@send
external measureLayoutWithFailure: (node, node, layoutMeasurement, unit => unit) => unit =
  "measureLayout"

module GalleryContent = {
  type props = {
    ref: React.ref<Nullable.t<node>>,
    testID: option<string>,
    style: NativeStyle.t,
    onLayout: E.sizeEvent => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module GalleryScroll = {
  type props = {
    ref: React.ref<Nullable.t<BrowserNavigation.scrollHandle>>,
    role: [#group],
    @as("aria-roledescription") ariaRoleDescription: string,
    @as("aria-label") ariaLabel: string,
    horizontal: bool,
    pagingEnabled: bool,
    overScrollMode: [#auto],
    snapToOffsets: option<array<float>>,
    snapToEnd: bool,
    decelerationRate: option<[#fast]>,
    showsHorizontalScrollIndicator: bool,
    directionalLockEnabled: bool,
    nestedScrollEnabled: bool,
    alwaysBounceVertical: bool,
    scrollEventThrottle: float,
    onScroll: E.scrollEvent => unit,
    onScrollBeginDrag: unit => unit,
    onScrollEndDrag: E.scrollEvent => unit,
    onMomentumScrollBegin: unit => unit,
    onMomentumScrollEnd: E.scrollEvent => unit,
    style: NativeStyle.t,
    contentContainerStyle: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "ScrollView"
}

module GallerySlide = {
  type props = {
    testID: option<string>,
    collapsable: bool,
    role: [#group],
    @as("aria-roledescription") ariaRoleDescription: string,
    @as("aria-label") ariaLabel: option<string>,
    style: NativeStyle.t,
    onLayout: E.sizeEvent => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"

  type focusProps = {
    ...props,
    ref: ReactRef.callback<unknown>,
    tabIndex: option<int>,
  }

  @module("react-native") external focusable: React.component<focusProps> = "View"

  type webFocusProps = {
    ...focusProps,
    onFocus: unit => unit,
  }

  @module("react-native") external webFocusable: React.component<webFocusProps> = "View"
}

module MomentumScroll = {
  type props = {
    style: NativeStyle.t,
    scrollEnabled: bool,
    onMomentumScrollBegin: unit => unit,
    onMomentumScrollEnd: unit => unit,
    contentContainerStyle: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "ScrollView"
}

module AccessibleButton = {
  type props = {
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module Trigger = {
  type props = {ref: React.ref<Nullable.t<node>>, collapsable: bool, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module ExpandableScroll = {
  type props = {
    style: NativeStyle.t,
    scrollEnabled: bool,
    contentContainerStyle: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "ScrollView"
}

module ModalAccessible = {
  type props = {
    style: NativeStyle.t,
    @as("aria-modal") ariaModal: bool,
    accessibilityViewIsModal: bool,
    @as("aria-hidden") ariaHidden: bool,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

@send external boundingClientRect: node => NativeDimensions.rect = "getBoundingClientRect"

module EventBoundary = {
  type props = {
    style: option<NativeStyle.t>,
    children: option<React.element>,
    onStartShouldSetResponder: E.propagationEvent => bool,
    onTouchEnd: E.propagationEvent => unit,
    onClick: E.propagationEvent => unit,
    onKeyDown: option<E.propagationEvent => unit>,
  }

  @module("react-native") external make: React.component<props> = "View"
}

// Preserve explicitly undefined host props when forwarding an open child.
module TestChildrenView = {
  type props = {testID: option<string>, style: NativeStyle.t, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

// A layout callback used only to trigger visibility measurement; callers do
// not consume the native layout event.
module VisibilityLayout = {
  type props = {
    ref: React.ref<Nullable.t<node>>,
    onLayout: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module LiveRegion = {
  type props = {
    accessibilityLiveRegion: [#none | #polite | #assertive],
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module PointerContainer = {
  type props = {
    style: NativeStyle.t,
    onPointerMove: ReactEvent.Pointer.t => unit,
    onPointerUp: unit => unit,
    onPointerCancel: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

// An explicitly present optional test ID and web data attributes are forwarded unchanged.
module TestPlaceholder = {
  type props = {testID: Nullable.t<string>}
  @module("react-native") external make: React.component<props> = "View"
}

module DataView = {
  type props = {
    testID: Nullable.t<string>,
    dataSet: dict<option<string>>,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module RefAriaChildren = {
  type props = {
    style: NativeStyle.t,
    @as("aria-disabled") ariaDisabled: bool,
    ref: React.ref<Nullable.t<node>>,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module NullableRefChildren = {
  type props = {ref: React.ref<Nullable.t<node>>, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module NullableRefStyle = {
  type props = {ref: React.ref<Nullable.t<node>>, style: NativeStyle.t, children?: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module CaptureRef = {
  type props = {
    ref: ReactRef.t<node>,
    collapsable: bool,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

// A keyed layout marker can hold a native object ref without children or style.
module RefLayoutMarker = {
  type props = {ref: React.ref<Nullable.t<node>>, onLayout: unit => unit}
  @module("react-native") external make: React.component<props> = "View"
}

type topRect = {top: float, height: float}
@send external getBoundingClientRectWithTop: node => topRect = "getBoundingClientRect"

module HoverRegion = {
  type props = {
    style: NativeStyle.t,
    onClick?: unit => unit,
    onMouseOver?: unit => unit,
    onMouseOut?: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module AccessibilityHidden = {
  type props = {
    style: NativeStyle.t,
    accessible?: bool,
    pointerEvents?: [#none],
    @as("aria-hidden") ariaHidden: bool,
    accessibilityElementsHidden: bool,
    importantForAccessibility: [#"no-hide-descendants"],
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module LabeledRole = {
  type props = {
    accessibilityLabel?: string,
    accessibilityHint?: string,
    style?: NativeStyle.t,
    role: [#tablist | #radiogroup | #tabpanel],
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module PositionedLayout = {
  type props = {
    style: NativeStyle.t,
    onLayout: NativeEvents.layoutEvent => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module ProgressChildren = {
  type props = {
    style: NativeStyle.t,
    accessibilityRole: [#progressbar],
    accessibilityLabel: string,
    accessibilityHint: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

// Native measurement APIs shared by scrollable tab controls.
type rectEdges = {left: float, top: float, width: float, height: float}
@send external nodeBoundingRect: node => rectEdges = "getBoundingClientRect"
@send external scrollBoundingRect: scrollView => rectEdges = "getBoundingClientRect"

module CallbackLayout = {
  type props = {ref: anchorRef, onLayout: unit => unit, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

// The React Native Web ref is a DOM element; call only behind the web guard.
@send external setAttribute: (node, string, string) => unit = "setAttribute"

// Native host event targets can be raw objects. The caller validates the result.
@module("react-native") external findNodeHandleRaw: unknown => unknown = "findNodeHandle"

module DetailedStyledLayout = {
  type props = {onLayout?: E.layoutEvent => unit, style: NativeStyle.t, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module DialogSurface = {
  type props = {
    role: [#dialog],
    @as("aria-role") ariaRole: [#dialog],
    @as("aria-label") ariaLabel: option<string>,
    @as("aria-labelledby") ariaLabelledBy: option<string>,
    @as("aria-describedby") ariaDescribedBy: option<string>,
    onClick: E.propagationEvent => unit,
    onStartShouldSetResponder: E.gestureResponderEvent => bool,
    onTouchEnd: E.propagationEvent => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module WebListRow = {
  type props = {
    ref: React.ref<Nullable.t<Dom.element>>,
    dataSet: {listRow: string},
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module WebRefView = {
  type props = {
    ref: React.ref<Nullable.t<Dom.element>>,
    style?: NativeStyle.t,
    children?: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module WebListSurface = {
  type props = {
    ref: React.ref<Nullable.t<Dom.element>>,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module Linked = {
  type props = {style: option<NativeStyle.t>, href: option<string>, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module HeaderMeasureView = {
  type props = {
    ref: React.ref<Null.t<node>>,
    pointerEvents: [#auto | #"box-none"],
    collapsable: bool,
    onLayout: E.sizeEvent => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

@send
external measureOptionalHeight: (node, (float, float, float, option<float>) => unit) => unit =
  "measure"

module CollapsableLayoutMarker = {
  type props = {collapsable: bool, onLayout: E.sizeEvent => unit}
  @module("react-native") external make: React.component<props> = "View"
}

@module("react-native") external rawScroll: React.component<dict<unknown>> = "ScrollView"
@send external scrollableDomNode: scrollView => Nullable.t<Dom.element> = "getScrollableNode"
@send external horizontalRect: node => BrowserGeometry.horizontalRect = "getBoundingClientRect"

module MeasuredRef = {
  type props = {
    ref: React.ref<Null.t<node>>,
    collapsable: bool,
    onLayout?: NativeEvents.sizeEvent => unit,
    style?: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

@send
external measureLayoutOptional: (
  node,
  node,
  (option<float>, option<float>, float, float) => unit,
) => unit = "measureLayout"

@send
external measureOptionalPage: (
  node,
  (float, float, float, float, option<float>, option<float>) => unit,
) => unit = "measure"

module ModalFocus = {
  type props = {accessibilityViewIsModal: bool, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

// On web, the View reference is the actual DOM element, not a native handle.
module WebPointer = {
  type props = {
    ref?: ReactRef.callback<Dom.element>,
    onPointerMove?: unit => unit,
    onPointerLeave?: unit => unit,
    onMouseUp?: unit => unit,
    style?: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}
