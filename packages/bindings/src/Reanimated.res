// Typed Reanimated values and component boundaries for the installed runtime.
type sharedValue<'a>
type derivedValue<'a>
type timingConfig = {duration: float}
type timingFn = (float, timingConfig) => float
type timingNoConfigFn = float => float
type sequenceFn = (float, float) => float
type interpolateFn = (float, array<float>, array<float>) => float
type clampFn = (float, float, float) => float
type interpolateColorFn = (float, array<float>, array<string>) => string

// Function-valued imports (rather than external calls) preserve a first-class
// reference when captured by an explicitly workletized callback. Capturing the
// whole module namespace would not match the original JS worklet closure.
@module("react-native-reanimated") external withTimingValue: timingFn = "withTiming"
@module("react-native-reanimated") external withTimingNoConfigValue: timingNoConfigFn = "withTiming"

@module("react-native-reanimated")
external interpolateColorValue: interpolateColorFn = "interpolateColor"

@module("react-native-reanimated") external withSequenceValue: sequenceFn = "withSequence"
@module("react-native-reanimated") external interpolateValue: interpolateFn = "interpolate"
@module("react-native-reanimated") external clampValue: clampFn = "clamp"
@module("react-native-reanimated") external useReducedMotion: unit => bool = "useReducedMotion"

@module("react-native-reanimated") external useSharedValue: 'a => sharedValue<'a> = "useSharedValue"

@module("react-native-reanimated")
external useDerivedValue: (unit => 'a) => derivedValue<'a> = "useDerivedValue"

@get external value: sharedValue<'a> => 'a = "value"
@send external get: sharedValue<'a> => 'a = "get"
@send external getDerived: derivedValue<'a> => 'a = "get"
@send external set: (sharedValue<'a>, 'a) => unit = "set"
@set external setValue: (sharedValue<'a>, 'a) => unit = "value"

@module("react-native-reanimated")
external useAnimatedStyle: (unit => NativeStyle.t) => NativeStyle.t = "useAnimatedStyle"

type builder
type builderSource = builder
@module("react-native-reanimated") external fadeIn: builderSource = "FadeIn"
@module("react-native-reanimated") external fadeOut: builderSource = "FadeOut"
@module("react-native-reanimated") external linearTransition: builderSource = "LinearTransition"
@module("react-native-reanimated") external zoomIn: builderSource = "ZoomIn"
@module("react-native-reanimated") external zoomOut: builderSource = "ZoomOut"
@module("react-native-reanimated") external fadeOutUp: builderSource = "FadeOutUp"
@send external duration: (builderSource, float) => builder = "duration"
@send external delay: (builder, float) => builder = "delay"
@send external springify: (builder, float) => builder = "springify"

type scaleTransform = {scale: float}
type animationValues = {opacity: float, transform: array<scaleTransform>}
type layoutAnimation = {animations: animationValues, initialValues: animationValues}
type layoutWorklet = unit => layoutAnimation

module View = {
  type props = {
    role?: [#navigation],
    testID?: string,
    style?: NativeStyle.t,
    accessible?: bool,
    onLayout?: NativeEvents.layoutEvent => unit,
    pointerEvents?: [#none | #auto | #"box-none"],
    accessibilityElementsHidden?: bool,
    importantForAccessibility?: [#auto | #"no-hide-descendants"],
    layout?: builder,
    entering?: builder,
    exiting?: builder,
    children?: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

type pressableProps = {
  style: NativeStyle.t,
  entering: layoutWorklet,
  exiting: layoutWorklet,
  onPress: unit => unit,
  onPressIn: unit => unit,
  onPressOut: unit => unit,
  children: React.element,
}

type nativePressableProps
@module("react-native") external pressable: React.component<nativePressableProps> = "Pressable"

@module("react-native-reanimated") @scope("default")
external createAnimatedPressable: React.component<nativePressableProps> => React.component<
  pressableProps,
> = "createAnimatedComponent"

@module("react-native-worklets") external scheduleOnRN: (unit => unit) => unit = "scheduleOnRN"

type easing
type easingTimingConfig = {duration: float, easing: easing}
@module("react-native-reanimated") @scope("Easing") external back: float => easing = "back"
@module("react-native-reanimated") @scope("Easing") external out: easing => easing = "out"
@module("react-native-reanimated") @scope("Easing") external inward: easing => easing = "in"
@module("react-native-reanimated") @scope("Easing") external quad: easing = "quad"
@module("react-native-reanimated") @scope("Easing") external linear: easing = "linear"
@module("react-native-reanimated") @scope("Easing") external inOut: easing => easing = "inOut"

@module("react-native-reanimated")
external withSequence4: (float, float, float, float) => float = "withSequence"

@module("react-native-reanimated")
external withTimingEasing: (float, easingTimingConfig) => float = "withTiming"

@module("react-native-reanimated") external withDelay: (float, float) => float = "withDelay"

type extrapolationConfig = {extrapolateRight: string, extrapolateLeft: string}
type extrapolation = {@as("CLAMP") clamp: string}
type interpolateWithConfigFn = (float, array<float>, array<float>, extrapolationConfig) => float

@module("react-native-reanimated")
external interpolateWithConfigValue: interpolateWithConfigFn = "interpolate"

@module("react-native-reanimated") external extrapolation: extrapolation = "Extrapolation"

// These retain required/optional prop shapes and native evaluation order.
module StyledView = {
  type props = {
    style: NativeStyle.t,
    entering?: builder,
    exiting?: builder,
    layout?: builder,
    accessibilityHint?: string,
    pointerEvents?: [#auto | #none | #"box-none"],
    renderToHardwareTextureAndroid?: bool,
    children?: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module TransitionView = {
  type props = {entering: builder, exiting: builder, style: NativeStyle.t, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module LayoutView = {
  type props = {
    style: NativeStyle.t,
    onLayout: NativeEvents.sizeEvent => unit,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module LayoutConfig = {
  type props = {skipEntering?: bool, skipExiting?: bool, children: React.element}
  @module("react-native-reanimated") external make: React.component<props> = "LayoutAnimationConfig"
}

type scrollView
type scrollEnd = {animated: bool}

@module("react-native-reanimated")
external useAnimatedRef: unit => React.ref<Nullable.t<scrollView>> = "useAnimatedRef"

@module("react-native-reanimated")
external useScrollOffset: React.ref<Nullable.t<scrollView>> => sharedValue<float> =
  "useScrollOffset"

@send external scrollToEnd: (scrollView, scrollEnd) => unit = "scrollToEnd"
@module("react-native-reanimated") external fadeInDown: builderSource = "FadeInDown"

// Native-only transitions can be explicitly undefined on web.
module OptionalTransitionView = {
  type props = {
    style?: NativeStyle.t,
    entering: option<builder>,
    exiting: option<builder>,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

// A scroll handler runs on the UI runtime; keep the actual event object and
// animated ref intact across worklet serialization.
type scrollEvent = {
  contentOffset: {"x": float, "y": float},
  contentSize: NativeEvents.size,
  layoutMeasurement: NativeEvents.size,
  velocity: Nullable.t<{"x": float, "y": Nullable.t<float>}>,
}

type scrollHandlers = {onScroll: scrollEvent => unit}
type scrollHandler

@module("react-native-reanimated")
external useAnimatedScrollHandler: scrollHandlers => scrollHandler = "useAnimatedScrollHandler"

// The compiler currently miscompiles first-class imported functions returning unit.
// The native result is discarded, so unknown preserves the actual function reference.
type scrollToNodeFn<'node> = (React.ref<Nullable.t<'node>>, float, float, bool) => unknown
@module("react-native-reanimated") external scrollToNodeValue: scrollToNodeFn<'node> = "scrollTo"
type scrollToFn = (React.ref<Nullable.t<scrollView>>, float, float, bool) => unknown
@module("react-native-reanimated") external scrollToValue: scrollToFn = "scrollTo"

@module("react-native-worklets")
external scheduleOnUI1: ('a => unit, 'a) => unit = "scheduleOnUI"

module ScrollView = {
  type props = {
    ref: React.ref<Nullable.t<scrollView>>,
    onScroll: scrollHandler,
    contentContainerStyle: NativeStyle.t,
    style: NativeStyle.t,
    keyboardShouldPersistTaps: [#always],
    onContentSizeChange: (float, float) => unit,
    onLayout: NativeEvents.layoutEvent => unit,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "ScrollView"
}

@send external getInnerViewRef: scrollView => Nullable.t<NativeView.node> = "getInnerViewRef"
@send external measure: (scrollView, NativeView.layoutMeasurement) => unit = "measure"
type scrollPosition = {y: float, animated: bool}
@send external scrollToOffset: (scrollView, scrollPosition) => unit = "scrollTo"
@send external getScrollableNode: scrollView => Nullable.t<Dom.element> = "getScrollableNode"

@module("react-native-reanimated") external fadeOutDown: builderSource = "FadeOutDown"
@module("react-native-reanimated") @scope("Easing") external cubic: easing = "cubic"
@send external easeBuilder: (builderSource, easing) => builder = "easing"

module ModalTransitionView = {
  type props = {
    entering: option<builder>,
    exiting: option<builder>,
    style: NativeStyle.t,
    accessibilityViewIsModal: bool,
    accessibilityRole: [#list],
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

@module("react-native-reanimated") external fadeInUp: builderSource = "FadeInUp"

module LayoutTransitionView = {
  type props = {layout: option<builder>, style?: NativeStyle.t, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

@module("react-native-reanimated")
external useAnimatedReaction: (unit => 'a, 'a => unit) => unit = "useAnimatedReaction"

@module("react-native-worklets")
external scheduleOnRNFloat: (float => unit, float) => unit = "scheduleOnRN"

// Native layout measurements with explicitly present (possibly undefined)
// entering props on visible items; other transition shapes remain separate.
module MeasuredItem = {
  type props = {
    entering: option<builder>,
    layout: builder,
    onLayout: NativeEvents.sizeEvent => unit,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module MeasuredExit = {
  type props = {
    exiting: builder,
    layout: builder,
    onLayout: NativeEvents.sizeEvent => unit,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module MeasuredRow = {
  type props = {
    pointerEvents: [#"box-none"],
    layout: builder,
    onLayout: NativeEvents.sizeEvent => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

type frameCallback

@module("react-native-reanimated")
external useFrameCallback: (unit => unit, bool) => frameCallback = "useFrameCallback"

@send external setFrameActive: (frameCallback, bool) => unit = "setActive"

@module("react-native-worklets")
external scheduleOnRN2: (('a, 'b) => unit, 'a, 'b) => unit = "scheduleOnRN"

@module("react-native-worklets")
external scheduleOnRNString: (string => unit, string) => unit = "scheduleOnRN"

type animatedRef
type rightExtrapolationConfig = {extrapolateRight: string}

@unboxed
type interpolateOptions =
  Right(rightExtrapolationConfig) | Extrapolate(string) | @as(undefined) NoConfig

type interpolateOptionsFn = (float, array<float>, array<float>, interpolateOptions) => float

@module("react-native-reanimated")
external interpolateOptionsValue: interpolateOptionsFn = "interpolate"

@module("react-native-reanimated")
external useAnimatedProps: (unit => 'a) => 'a = "useAnimatedProps"

@module("react-native-reanimated")
external useReactionWithPrevious: (unit => 'a, ('a, Null.t<'a>) => unit) => unit =
  "useAnimatedReaction"

@module("react-native-worklets")
external scheduleOnRNBool: (bool => unit, bool) => unit = "scheduleOnRN"

@module("react-native-reanimated") @scope("default")
external createAnimatedComponent: React.component<'a> => React.component<'a> =
  "createAnimatedComponent"

@module("react-native-reanimated") @scope("default")
external createAnimatedComponentDefault: React.component<'a> => React.component<'a> =
  "createAnimatedComponent"

module RefView = {
  type props = {
    ref: option<animatedRef>,
    collapsable?: bool,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

type easingValues = {
  cubic: easing,
  out: easing => easing,
  @as("in") inward: easing => easing,
  inOut: easing => easing,
}

@module("react-native-reanimated") external easingValues: easingValues = "Easing"
type timingEasingFn = (float, easingTimingConfig) => float
@module("react-native-reanimated") external withTimingEasingValue: timingEasingFn = "withTiming"

module AccordionView = {
  type props = {
    style: option<NativeStyle.t>,
    entering: builder,
    exiting: builder,
    pointerEvents: [#auto | #"box-none"],
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

@module("react-native-reanimated")
external useViewAnimatedRef: unit => animatedRef = "useAnimatedRef"

module BareRefView = {
  type props = {ref: animatedRef, collapsable: bool, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

@val external inWorklet: bool = "_WORKLET"

module AccessibleLayoutView = {
  type props = {
    pointerEvents: [#auto | #none],
    @as("aria-hidden") ariaHidden: bool,
    accessibilityElementsHidden: bool,
    importantForAccessibility: [#auto | #"no-hide-descendants"],
    onLayout: NativeEvents.layoutEvent => unit,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

// A typed animated ref for callers whose concrete component node is supplied
// by the app. React Native's animated ref retains the actual node in .current.
@module("react-native-reanimated")
external useAnimatedNodeRef: unit => React.ref<Nullable.t<'node>> = "useAnimatedRef"

type animatedLayoutPressableProps = {
  accessibilityRole: [#button],
  style: NativeStyle.t,
  entering: builder,
  exiting: builder,
  onPress: unit => unit,
  children: React.element,
}

@module("react-native-reanimated") @scope("default")
external createAnimatedLayoutPressable: React.component<nativePressableProps> => React.component<
  animatedLayoutPressableProps,
> = "createAnimatedComponent"

module StyledRefView = {
  type props = {ref: animatedRef, collapsable: bool, style: NativeStyle.t, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

// A JS-thread measurement of the actual animated host ref.
type measuredDimensions = {
  x: float,
  y: float,
  width: float,
  height: float,
  pageX: float,
  pageY: float,
}

type measuredHost
@get @return(nullable) external animatedRefCurrent: animatedRef => option<measuredHost> = "current"

@send
external measureHost: (measuredHost, (float, float, float, float, float, float) => unit) => unit =
  "measure"

module UnstyledRefView = {
  type props = {ref: animatedRef, collapsable: bool, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

type springConfig = {damping: float, mass: float, stiffness: float}

@module("react-native-reanimated")
external withSpring: (float, springConfig) => float = "withSpring"

@module("react-native-reanimated")
external withTimingFinished: (float, timingConfig, option<bool> => unit) => float = "withTiming"

// These are the existing RN native ScrollView methods, including the callable
// ref object used by React's ref merge. Preserve the underlying native pointer.
type scrollResponder
type zoomRect = {x: float, y: float, width: float, height: float, animated: bool}
type zoomScrollEvent = {zoomScale: Nullable.t<float>}

type zoomScrollHandlers = {
  onScroll: zoomScrollEvent => unit,
  onBeginDrag: unit => unit,
  onEndDrag: unit => unit,
}

@module("react-native-reanimated")
external useAnimatedScrollCallback: unit => ReactRef.callback<scrollView> = "useAnimatedRef"

@get @return(nullable)
external scrollCallbackCurrent: ReactRef.callback<scrollView> => option<scrollView> = "current"

@send @return(nullable)
external getScrollResponder: scrollView => option<scrollResponder> = "getScrollResponder"

@send external scrollResponderZoomTo: (scrollResponder, zoomRect) => unit = "scrollResponderZoomTo"

@module("react-native-reanimated")
external useAnimatedZoomScrollHandler: zoomScrollHandlers => scrollHandler =
  "useAnimatedScrollHandler"

module ZoomScrollView = {
  type animatedProps = {bounces: bool}

  type props = {
    ref: ReactRef.callback<scrollView>,
    pinchGestureEnabled: bool,
    showsHorizontalScrollIndicator: bool,
    showsVerticalScrollIndicator: bool,
    maximumZoomScale: float,
    onScroll: scrollHandler,
    style: NativeStyle.t,
    animatedProps: animatedProps,
    centerContent: bool,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "ScrollView"
}

module HardwareRefView = {
  type props = {
    ref: animatedRef,
    style: NativeStyle.t,
    renderToHardwareTextureAndroid: bool,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

@module("react-native-worklets")
external scheduleOnRN1: ('a => unit, 'a) => unit = "scheduleOnRN"

@module("react-native-reanimated")
external springDefaults: dict<unknown> = "Reanimated3DefaultSpringConfig"

type springAnimatableFn<'a> = ('a, dict<unknown>) => 'a

@module("react-native-reanimated")
external withSpringAnimatableValue: springAnimatableFn<'a> = "withSpring"

type measureRefFn = animatedRef => Null.t<measuredDimensions>
type measureFrameFn = animatedRef => Nullable.t<NativeSafeArea.frame>
@module("react-native-reanimated") external measureRefValue: measureRefFn = "measure"
@module("react-native-reanimated") external measureFrameValue: measureFrameFn = "measure"
@get external animatedRefShadowNode: animatedRef => unknown = "value"

type setNativePropsFn = (animatedRef, {"opacity": float}) => unknown
@module("react-native-reanimated") external setNativePropsValue: setNativePropsFn = "setNativeProps"

@send external modify: (sharedValue<'a>, 'a => 'a) => unit = "modify"

type clampedSpringConfig = {mass: float, damping: float, stiffness: float, overshootClamping: bool}
type clampedSpringFn = (float, clampedSpringConfig) => float
@module("react-native-reanimated") external withClampedSpringValue: clampedSpringFn = "withSpring"
type reduceMotion

@module("react-native-reanimated") @scope("ReduceMotion")
external reduceMotionNever: reduceMotion = "Never"

type motionSpringConfig = {
  stiffness: float,
  damping: float,
  mass: float,
  reduceMotion: reduceMotion,
}

type motionSpringFn = (float, motionSpringConfig) => float
@module("react-native-reanimated") external withMotionSpringValue: motionSpringFn = "withSpring"

@module("react-native-worklets") external scheduleOnUI: (unit => unit) => unit = "scheduleOnUI"

@module("react-native-worklets")
external scheduleOnUI3: (('a, 'b, 'c) => unit, 'a, 'b, 'c) => unit = "scheduleOnUI"

@module("react-native-worklets")
external scheduleOnRNReturning: (unit => 'a) => unit = "scheduleOnRN"

@module("react-native-worklets")
external scheduleOnRNReturning1: ('a => 'b, 'a) => unit = "scheduleOnRN"

module RefLayoutView = {
  type props = {
    ref: animatedRef,
    style: NativeStyle.t,
    collapsable: bool,
    onLayout: NativeEvents.sizeEvent => unit,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

// Unset styles and platform-specific transitions remain explicitly undefined.
module TestLayoutView = {
  type props = {
    testID: option<string>,
    layout: option<builder>,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module EnteringChildrenView = {
  type props = {entering: option<builder>, style: NativeStyle.t, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

@module("react-native-reanimated") external slideInRight: builderSource = "SlideInRight"
@module("react-native-reanimated") external slideOutLeft: builderSource = "SlideOutLeft"

module NativeExitView = {
  type props = {exiting: option<builder>, style: NativeStyle.t, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

@module("react-native-reanimated") external slideInLeft: builderSource = "SlideInLeft"
@module("react-native-reanimated") external slideOutRight: builderSource = "SlideOutRight"

module NativeAnimatedLayoutView = {
  type props = {
    entering: builder,
    exiting: builder,
    layout: option<builder>,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

// Native draggable-list worklet callables and optional default frame activation.
@module("react-native-reanimated")
external useFrameCallbackDefault: (unit => unit) => frameCallback = "useFrameCallback"

type springPreset
type presetSpringFn = (float, springPreset) => float

@module("react-native-reanimated")
external reanimated3DefaultSpringConfig: springPreset = "Reanimated3DefaultSpringConfig"

@module("react-native-reanimated") external withPresetSpringValue: presetSpringFn = "withSpring"
type timingFinishedFn = (float, timingConfig, option<bool> => unit) => float
@module("react-native-reanimated") external withTimingFinishedValue: timingFinishedFn = "withTiming"
type measureScrollFn = React.ref<Nullable.t<scrollView>> => Nullable.t<measuredDimensions>
type measureListFn = animatedRef => Nullable.t<measuredDimensions>
@module("react-native-reanimated") external measureScrollValue: measureScrollFn = "measure"
@module("react-native-reanimated") external measureListValue: measureListFn = "measure"

module MeasuredListView = {
  type props = {ref: animatedRef, style: NativeStyle.t, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module DragHandleView = {
  type props = {
    testID: string,
    style: NativeStyle.t,
    hitSlop: NativeEvents.hitSlop,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

// A layout animation whose worklet translates a child vertically.
module TranslateYLayout = {
  type transform = {translateY: float}
  type values = {opacity: float, transform: array<transform>}
  type animation = {animations: values, initialValues: values}
  type worklet = unit => animation
}

module TranslateYEnteringView = {
  type props = {entering: option<TranslateYLayout.worklet>, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module TranslateYExitView = {
  type props = {
    entering: option<TranslateYLayout.worklet>,
    style: NativeStyle.t,
    @as("aria-disabled") ariaDisabled: bool,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

// Native percentage-keyed keyframe definitions and the actual mutable builder.
module Keyframe = {
  type frame = {opacity?: float, transform?: array<scaleTransform>}

  @new @module("react-native-reanimated")
  external make: dict<frame> => builder = "Keyframe"
}

module EnteringOnlyChildrenView = {
  type props = {entering: Nullable.t<builder>, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module EnteringStyleView = {
  type props = {entering: builder, style: NativeStyle.t}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module EnteringPointerView = {
  type props = {
    entering: builder,
    pointerEvents: [#none],
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

module LayoutStyle = {
  type props = {layout: builder, style: NativeStyle.t}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

@module("react-native-reanimated") @scope("Easing") external exp: easing = "exp"

// A no-op numeric SharedValue used before a shell provider is mounted. It
// implements the same actual raw fallback value/methods as the native API.
type emptyFloatSharedValue = {
  mutable value: float,
  addListener: unit => unit,
  removeListener: unit => unit,
  modify: unit => unit,
  get: unit => float,
  set: unit => unit,
}

external emptySharedValueView: emptyFloatSharedValue => sharedValue<float> = "%identity"

let createEmptyFloatSharedValue = () =>
  emptySharedValueView({
    value: 0.,
    addListener: () => (),
    removeListener: () => (),
    modify: () => (),
    get: () => 0.,
    set: () => (),
  })

@module("react-native-reanimated")
external withTimingEasingCallback: (float, easingTimingConfig, unit => unit) => float = "withTiming"

// Reanimated's contextual handlers forward the same UI-runtime event/context.
type contextualScrollHandlers<'context> = {
  onBeginDrag?: (scrollEvent, 'context) => unit,
  onEndDrag?: (scrollEvent, 'context) => unit,
  onScroll?: (scrollEvent, 'context) => unit,
  onMomentumEnd?: (scrollEvent, 'context) => unit,
}

@module("react-native-worklets")
external scheduleOnUI2: (('a, 'b) => unit, 'a, 'b) => unit = "scheduleOnUI"

type timingEasingFinishedFn = (float, easingTimingConfig, option<bool> => unit) => float

@module("react-native-reanimated")
external withTimingEasingFinishedValue: timingEasingFinishedFn = "withTiming"

module AriaHiddenView = {
  type props = {@as("aria-hidden") ariaHidden: bool, style: NativeStyle.t, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

type interpolateClampedFn = (float, array<float>, array<float>, [#clamp]) => float

@module("react-native-reanimated")
external interpolateClampedValue: interpolateClampedFn = "interpolate"

@module("react-native-reanimated") @scope("ReduceMotion")
external reduceMotionSystem: reduceMotion = "System"

type motionTimingConfig = {duration: float, reduceMotion: reduceMotion}

@module("react-native-reanimated")
external withTimingMotionFinished: (float, motionTimingConfig, option<bool> => unit) => float =
  "withTiming"

type rgbOptions = {gamma: float}
type interpolateRgbFn = (float, array<float>, array<string>, [#RGB], rgbOptions) => string

@module("react-native-reanimated")
external interpolateRgbValue: interpolateRgbFn = "interpolateColor"

module StyledText = {
  type props = {style: NativeStyle.t, children: React.element}

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "Text"
}

@send external scrollToY: (scrollView, {y: float, animated: bool}) => unit = "scrollTo"

@module("react-native-reanimated") external withRepeat: (float, int, bool) => float = "withRepeat"
@module("react-native-reanimated") external withRepeatValue: (float, int) => float = "withRepeat"

@module("react-native-reanimated")
external cancelAnimation: sharedValue<'a> => unit = "cancelAnimation"

@module("react-native-reanimated")
external useAnimatedScrollHandlerWithContext: contextualScrollHandlers<'context> => scrollHandler =
  "useAnimatedScrollHandler"

@module("react-native-reanimated") external slideInDown: builderSource = "SlideInDown"
@module("react-native-reanimated") external slideOutDown: builderSource = "SlideOutDown"

module ModalSlideView = {
  type props = {
    entering: builder,
    exiting: builder,
    style: NativeStyle.t,
    @as("aria-modal") ariaModal: bool,
    accessibilityViewIsModal: bool,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

@send external scrollToXY: (scrollView, {x: float, y: float, animated: bool}) => unit = "scrollTo"

module TabScroll = {
  type props = {
    testID: string,
    horizontal: bool,
    showsHorizontalScrollIndicator: bool,
    ref: React.ref<Nullable.t<scrollView>>,
    contentContainerStyle: NativeStyle.t,
    onLayout: NativeEvents.sizeEvent => unit,
    onScrollBeginDrag: unit => unit,
    onScroll: NativeEvents.scrollEvent => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "ScrollView"
}

module AlertView = {
  type props = {
    accessible: bool,
    role: [#alert],
    accessibilityHint: string,
    accessibilityLabel: string,
    onAccessibilityEscape: unit => unit,
    importantForAccessibility: [#yes | #"no-hide-descendants"],
    accessibilityViewIsModal: bool,
    accessibilityElementsHidden: bool,
    style: NativeStyle.t,
    children: React.element,
  }

  @module("react-native-reanimated") @scope("default")
  external make: React.component<props> = "View"
}

// The native animation callback is optional; a single first-class typed
// function preserves one captured withTiming reference in nested worklets.
type timingEasingCallbackFn = (float, easingTimingConfig, ~callback: unit => unit=?) => float

@module("react-native-reanimated")
external withTimingEasingCallbackValue: timingEasingCallbackFn = "withTiming"

@module("react-native-reanimated")
external withSpringFinished: (float, springConfig, option<bool> => unit) => float = "withSpring"

// The observed values here already include null, which is also the native
// initial previous-value sentinel.
@module("react-native-reanimated")
external useNullableReaction: (unit => Null.t<'a>, (Null.t<'a>, Null.t<'a>) => unit) => unit =
  "useAnimatedReaction"
