module E = NativeEvents

type props = {
  accessibilityRole: [#button],
  accessibilityLabel?: string,
  accessibilityHint?: string,
  hitSlop?: E.hitSlop,
  style?: NativeStyle.t,
  onPress: unit => unit,
  onPointerEnter?: unit => unit,
  onPointerMove?: unit => unit,
  onPointerLeave?: unit => unit,
  children?: React.element,
}

@module("react-native") external make: React.component<props> = "Pressable"

// Preserve native prop evaluation order for the different event/state shapes.
module Web = {
  type props = {
    accessibilityRole: [#button],
    role: [#button],
    onPress: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module Tab = {
  type props = {
    accessibilityRole: [#tab],
    accessibilityState: E.accessibilityState,
    accessibilityLabel?: string,
    accessibilityHint: string,
    hitSlop?: E.hitSlop,
    style: NativeStyle.t,
    onLayout?: E.layoutEvent => unit,
    onPress: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module Expandable = {
  type props = {
    testID: string,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityState: E.accessibilityState,
    hitSlop: E.hitSlop,
    onPress: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

// These existing call sites explicitly forward undefined rather than omitting
// the optional JS values; keep the distinction in the component signature.
module OptionalAction = {
  type props = {
    accessible: bool,
    accessibilityLabel: string,
    accessibilityHint: option<string>,
    style: NativeStyle.t,
    onPress: option<unit => unit>,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module Accessible = {
  type props = {
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityRole: [#button],
    onPress: unit => unit,
    children: option<React.element>,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

@module("react-native") external raw: React.component<dict<unknown>> = "Pressable"

module Raw = {
  @module("react-native") external make: React.component<dict<unknown>> = "Pressable"
}

module StyledAction = {
  type props = {
    style: NativeStyle.t,
    onPress: unit => unit,
    accessibilityRole?: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module HoverAction = {
  type props = {
    style: NativeStyle.t,
    onPress: unit => unit,
    onPointerEnter: unit => unit,
    accessibilityRole: [#button],
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module DynamicAction = {
  type state = {pressed: bool}

  type props = {
    accessibilityRole: [#button],
    onPress: unit => unit,
    style: state => NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

// Call sites forwarding the platform helper's explicit undefined hitSlop.
module NativeHitSlop = {
  type props = {
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    hitSlop: option<E.hitSlop>,
    style: NativeStyle.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

type pressedState = {pressed: bool, hovered?: bool, focused?: bool}

module Pressed = {
  type props = {
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    onPress: unit => unit,
    hitSlop?: float,
    style: pressedState => NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module Radio = {
  type state = {selected: bool, checked: bool}

  type props = {
    key?: string,
    testID: string,
    accessibilityRole: [#radio],
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityState: state,
    @as("aria-checked") ariaChecked: bool,
    hitSlop: float,
    onPress: unit => unit,
    style: pressedState => NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module Image = {
  type props = {
    testID: option<string>,
    onPress: option<unit => unit>,
    accessibilityRole: [#image],
    accessibilityLabel: option<string>,
    accessibilityHint: string,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module ImageAction = {
  type props = {
    testID: string,
    onPress: unit => unit,
    accessibilityRole: [#image],
    accessibilityLabel: string,
    accessibilityHint: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

type imageRipple = {color: string, foreground: bool}

module DynamicImage = {
  type props = {
    onPress: unit => unit,
    onLongPress: option<unit => unit>,
    onPressIn: option<unit => unit>,
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityRole: [#button],
    android_ripple: imageRipple,
    style: pressedState => NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module StaticImage = {
  type props = {
    onPress: option<unit => unit>,
    onPressIn: option<unit => unit>,
    onLongPress: option<unit => unit>,
    android_ripple: imageRipple,
    style: NativeStyle.t,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module FocusableImage = {
  type props = {
    ref: ReactRef.callback<unknown>,
    tabIndex: option<int>,
    onPress: option<unit => unit>,
    onPressIn: option<unit => unit>,
    onFocus: unit => unit,
    onBlur: unit => unit,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    android_ripple: imageRipple,
    style: pressedState => NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module HoverDot = {
  type props = {
    testID: string,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    onPress: unit => unit,
    onHoverIn: unit => unit,
    onHoverOut: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module BackdropAction = {
  type props = {
    accessibilityRole?: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    style: NativeStyle.t,
    onPress?: unit => unit,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module LightboxBackground = {
  type props<'result> = {
    accessibilityHint: option<string>,
    accessibilityLabel: string,
    onPress: unit => 'result,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props<'result>> = "Pressable"
}

module LabelAction = {
  type props = {
    accessibilityLabel: string,
    accessibilityHint: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module GestureButton = {
  type props = {
    style: NativeStyle.t,
    onPress: NativeEvents.gestureResponderEvent => unit,
    accessibilityRole: [#button],
    accessibilityHint: string,
    accessibilityLabel: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

// An accessible button that does not supply a style prop.
module RoleAction = {
  type props = {
    accessibilityRole: [#button],
    accessibilityLabel?: string,
    accessibilityHint?: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

// Explicit undefined role on web avoids nesting HTML buttons.
module HoverDynamicAction = {
  type props = {
    onPress: unit => unit,
    accessibilityRole: option<[#button]>,
    accessibilityLabel: string,
    accessibilityHint: string,
    onPointerEnter: unit => unit,
    onPointerLeave: unit => unit,
    style: pressedState => NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module Propagation = {
  type props = {
    accessible: bool,
    hitSlop: float,
    style: NativeStyle.t,
    onPress: E.propagationEvent => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

// Accessible action with an explicitly forwarded optional hint.
module HintedAction = {
  type props = {
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: option<string>,
    style: NativeStyle.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module FocusableButton = {
  type props = {
    @as("aria-label") ariaLabel: string,
    accessibilityLabel: string,
    accessibilityHint?: string,
    onPress: unit => unit,
    onPressIn: unit => unit,
    onPressOut: unit => unit,
    onFocus: unit => unit,
    onBlur: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module LabeledAction = {
  type props = {
    style: NativeStyle.t,
    onPress: unit => unit,
    accessibilityLabel: string,
    accessibilityHint: string,
    hitSlop?: NativeEvents.hitSlop,
    children?: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module HintHitSlopAction = {
  type props = {
    accessibilityRole: [#button],
    accessibilityHint: string,
    hitSlop: NativeEvents.hitSlop,
    onPress: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module NavigationRow = {
  type props = {
    testID?: string,
    accessible: bool,
    accessibilityRole: [#link | #button],
    accessibilityLabel?: string,
    accessibilityHint?: string,
    @as("aria-expanded") ariaExpanded?: bool,
    accessibilityActions?: array<E.accessibilityActionInfo>,
    onAccessibilityAction?: E.accessibilityActionEvent => unit,
    onPress: E.gestureResponderEvent => unit,
    onPointerEnter: unit => unit,
    onPointerLeave: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module NavigationLink = {
  type props = {
    accessibilityRole: [#link],
    accessibilityLabel: string,
    accessibilityHint: string,
    onPress: E.gestureResponderEvent => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module PointerPress = {
  type props<'result> = {
    accessibilityHint: option<string>,
    accessibilityLabel: string,
    style: NativeStyle.t,
    onPointerDown: NativeEvents.pointerEvent => unit,
    onPress: NativeEvents.gestureResponderEvent => 'result,
    children: React.element,
  }

  @module("react-native") external make: React.component<props<'result>> = "Pressable"
}

module AccessibleAction = {
  type props = {
    accessible: bool,
    onPress: unit => unit,
    accessibilityLabel: string,
    accessibilityHint: string,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

@unboxed
type styleInput =
  | Object(dict<unknown>)
  | Registered(float)
  | Array(array<NativeStyle.t>)
  | @as(null) Null
  | @as(undefined) Undefined
  | @as(false) False
  | Callback(pressedState => NativeStyle.t)

module Hover = {
  type overrides = {
    ref: option<ReactRef.t<NativeView.node>>,
    children: React.element,
    style: styleInput,
    onHoverIn: unit => unit,
    onHoverOut: unit => unit,
  }

  @val @scope("Object")
  external pressProps: (@as(json`{}`) _, dict<unknown>, overrides) => overrides = "assign"

  @module("react-native") external make: React.component<overrides> = "Pressable"
}

module LegacyLink = {
  type defaults = {
    testID: option<string>,
    style?: NativeStyle.t,
    onPress: option<E.gestureResponderEvent> => unit,
    accessible: option<bool>,
    accessibilityRole: [#link],
    accessibilityLabel?: string,
    accessibilityHint?: string,
    accessibilityActions?: array<E.accessibilityActionInfo>,
    onAccessibilityAction?: E.accessibilityActionEvent => unit,
    href?: string,
    dataSet: option<NativeView.dataSet>,
  }

  type renderProps = {...defaults, children: React.element}
  type ripple = {android_ripple: {color: string}}
  @module("react-native") external make: React.component<renderProps> = "Pressable"

  @val @scope("Object")
  external renderProps: (defaults, dict<unknown>, {children: React.element}) => renderProps =
    "assign"

  @val @scope("Object")
  external rippleProps: (
    defaults,
    dict<unknown>,
    ripple,
    {children: React.element},
  ) => renderProps = "assign"
}

module Scale = {
  type defaults = {
    accessibilityRole: [#button],
    onPressIn: E.gestureResponderEvent => unit,
    onPressOut: E.gestureResponderEvent => unit,
    style: NativeStyle.t,
  }

  type renderProps = {...defaults, children: React.element}
  @module("react-native") external make: React.component<renderProps> = "Pressable"

  @val @scope("Object")
  external renderProps: (defaults, dict<unknown>, {children: React.element}) => renderProps =
    "assign"
}

// Native pressable rest props carry optional callbacks; retain the raw receiver.
@get @return(nullable)
external rawPressIn: dict<unknown> => option<E.gestureResponderEvent => unit> = "onPressIn"

@get @return(nullable)
external rawPressOut: dict<unknown> => option<E.gestureResponderEvent => unit> = "onPressOut"

@send external invokePressIn: (dict<unknown>, E.gestureResponderEvent) => unit = "onPressIn"
@send external invokePressOut: (dict<unknown>, E.gestureResponderEvent) => unit = "onPressOut"

let invokePressInIfPresent = (props, event) =>
  if Option.isSome(rawPressIn(props)) {
    invokePressIn(props, event)
  }

let invokePressOutIfPresent = (props, event) =>
  if Option.isSome(rawPressOut(props)) {
    invokePressOut(props, event)
  }

module HoverLink = {
  type props = {
    accessibilityRole: [#link],
    accessibilityLabel: string,
    accessibilityHint: string,
    onPress: unit => unit,
    onHoverIn: unit => unit,
    onHoverOut: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module FocusCapture = {
  type props = {accessible: bool}
  @module("react-native") external make: React.component<props> = "Pressable"
}

module FocusGuard = {
  type props = {
    accessible?: bool,
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityActions: array<E.accessibilityActionInfo>,
    onAccessibilityAction: E.accessibilityActionEvent => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

// A hover selection invokes the same native press callback without an event.
// Reflect.apply preserves the original zero-argument call, not f(undefined).
type optionalPress = option<E.gestureResponderEvent> => unit

@val @scope("Reflect")
external invokeWithoutEvent: (optionalPress, @as(json`undefined`) _, @as(json`[]`) _) => unit =
  "apply"

module TestAction = {
  type props<'result> = {
    testID: string,
    onPress: unit => 'result,
    accessibilityRole: [#button],
    style: NativeStyle.t,
  }

  @module("react-native") external make: React.component<props<'result>> = "Pressable"
}

// A focus-managed Pressable with a static style and gallery-provided ref.
module FocusableTarget = {
  type props = {
    ref: ReactRef.callback<unknown>,
    tabIndex: option<int>,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    testID: string,
    onPress: unit => unit,
    onFocus: unit => unit,
    onBlur: unit => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}
