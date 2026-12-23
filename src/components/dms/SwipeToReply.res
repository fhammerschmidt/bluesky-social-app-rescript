module Animated = Bindings.Reanimated
module Gesture = Bindings.GestureHandler
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView

type props = {
  isFromSelf: bool,
  onReply: unit => unit,
  enabled?: bool,
  children: Gesture.panGesture => React.element,
}

type haptics = {threshold: unit => unit}
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
type spaces = {md: float}
type tokens = {space: spaces}
@module("#/alf") external tokens: tokens = "tokens"
// The threshold is both the arming point and the start of diminishing resistance.
let activationThreshold = 56.0
let maxOvershoot = 32.0
let iconDiameter = 32.0
let effectivelyDisabledOffset = 200.0

let applyResistance =
  @directive("'worklet'") (value: float) => {
    let abs = Math.abs(value)
    if abs <= activationThreshold {
      value
    } else {
      let sign = value < 0.0 ? -1.0 : 1.0
      let excess = abs -. activationThreshold
      sign *. (activationThreshold +. maxOvershoot *. (1.0 -. Math.exp(-.excess /. maxOvershoot)))
    }
  }

// Pass the original gesture to the consumer so its reply swipe and other
// context-menu gestures compete in one arbitration group.
let \"SwipeToReply" = (props: props) => {
  let t = Ui.useTheme()
  let {threshold: playThresholdHaptic} = useHaptics()
  let isReducedMotion = Animated.useReducedMotion()
  let transX = Animated.useSharedValue(0.0)
  let hit = Animated.useSharedValue(false)
  let iconScale = Animated.useSharedValue(1.0)
  let timing = Animated.withTimingValue
  let sequence = Animated.withSequenceValue
  let runPop =
    @directive("'worklet'") () =>
      if !isReducedMotion {
        iconScale->Animated.set(
          sequence(timing(1.2, {duration: 175.0}), timing(1.0, {duration: 100.0})),
        )
      }
  let isFromSelf = props.isFromSelf
  let onReply = props.onReply
  let swipeGesture = Gesture.usePanGesture({
    enabled: props.enabled->Option.getOr(true),
    // Arm only on the inward axis; reserve the outward drag for navigation.
    activeOffsetX: isFromSelf
      ? [-10.0, effectivelyDisabledOffset]
      : [-.effectivelyDisabledOffset, 10.0],
    failOffsetY: [-10.0, 10.0],
    onUpdate: @directive("'worklet'") event => {
      let dir = isFromSelf ? Math.min(event.translationX, 0.0) : Math.max(event.translationX, 0.0)
      transX->Animated.set(applyResistance(dir))
      let pastThreshold = Math.abs(transX->Animated.get) >= activationThreshold
      if pastThreshold && !(hit->Animated.get) {
        hit->Animated.set(true)
        runPop()
        Animated.scheduleOnRN(playThresholdHaptic)
      } else if !pastThreshold && hit->Animated.get {
        hit->Animated.set(false)
      }
    },
    onDeactivate: @directive("'worklet'") () =>
      if hit->Animated.get {
        Animated.scheduleOnRN(onReply)
      },
    // Return home and clear the threshold on both a clean end and cancellation.
    onFinalize: @directive("'worklet'") () => {
      transX->Animated.set(timing(0.0, {duration: 200.0}))
      hit->Animated.set(false)
    },
  })
  let contentStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"transform": JsValue.toUnknown([{"translateX": transX->Animated.get}])},
  ))
  let clamp = Animated.clampValue
  let interpolate = Animated.interpolateValue
  let iconStyle = Animated.useAnimatedStyle(@directive("'worklet'") () => {
    let progress = clamp(Math.abs(transX->Animated.get) /. activationThreshold, 0.0, 1.0)
    Style.Object(
      dict{
        "opacity": JsValue.toUnknown(progress),
        "transform": JsValue.toUnknown([
          {"scale": iconScale->Animated.get *. interpolate(progress, [0.0, 1.0], [0.5, 1.0])},
        ]),
      },
    )
  })
  <View style={Style.Array([Ui.flex1, Ui.relative])}>
    <Animated.View
      pointerEvents=#none
      style={Style.Array([
        Ui.absolute,
        Ui.justifyCenter,
        Style.Object(dict{"top": JsValue.toUnknown(0.0), "bottom": JsValue.toUnknown(0.0)}),
        Style.Object(
          isFromSelf
            ? dict{"right": JsValue.toUnknown(tokens.space.md)}
            : dict{"left": JsValue.toUnknown(tokens.space.md)},
        ),
        iconStyle,
      ])}
    >
      <View
        style={Style.Array([
          Ui.justifyCenter,
          Ui.alignCenter,
          Ui.roundedFull,
          Style.Object(t.atoms->DmEmojiUi.bgContrast50),
          Style.Object(
            dict{
              "width": JsValue.toUnknown(iconDiameter),
              "height": JsValue.toUnknown(iconDiameter),
            },
          ),
        ])}
      >
        {React.jsx(
          SvgIconArrowCornerDownRight.\"ArrowCornerDownRight_Stroke2_Corner3_Rounded",
          dict{
            "size": JsValue.toUnknown("sm"),
            "style": JsValue.toUnknown(t.atoms.text_contrast_medium),
          },
        )}
      </View>
    </Animated.View>
    <Animated.View
      style={Style.Array([
        Style.Object(dict{"maxWidth": JsValue.toUnknown(Util.\"MESSAGE_BUBBLE_MAX_WIDTH")}),
        isFromSelf ? Ui.selfEnd : Ui.selfStart,
        contentStyle,
      ])}
    >
      {props.children(swipeGesture)}
    </Animated.View>
  </View>
}

let \"SwipeToReply" = React.component(\"SwipeToReply")
