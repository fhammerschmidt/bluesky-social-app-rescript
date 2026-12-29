module Style = NativeStyle
module Ui = RescriptUi

type props = {...PressableScale.props, icon: React.element}
type sizes = {sizeRegular: Style.t, sizeLarge: Style.t, outer: Style.t}

let styles: sizes = NativeApi.StyleSheet.create({
  sizeRegular: Style.Object(
    dict{
      "width": JsValue.toUnknown(56),
      "height": JsValue.toUnknown(56),
      "borderRadius": JsValue.toUnknown(30),
    },
  ),
  sizeLarge: Style.Object(
    dict{
      "width": JsValue.toUnknown(70),
      "height": JsValue.toUnknown(70),
      "borderRadius": JsValue.toUnknown(35),
    },
  ),
  outer: Style.Object(
    dict{
      "position": JsValue.toUnknown(AppEnv.isWeb ? "fixed" : "absolute"),
      "zIndex": JsValue.toUnknown(1),
      "cursor": JsValue.toUnknown("pointer"),
    },
  ),
})

// A fast iOS tap still plays two distinct haptics, at least 50ms apart.
let minHapticGapMs = 50.

@react.componentWithProps
let make = (props: props) => {
  let {?testID, icon, ?onPress, ?style} = props
  let rest = JsObject.omitBabelRest(props, ["testID", "icon", "onPress", "style"])
  let insets = NativeSafeArea.useInsets()
  let {gtMobile} = Breakpoints.useBreakpoints()
  let theme = Ui.useTheme()
  let haptics = Haptics.useHaptics()
  let pressInHapticAt = React.useRef(0.)
  let fabTransform = UseMinimalShellTransform.useMinimalShellFabTransform()
  let size = gtMobile ? styles.sizeLarge : styles.sizeRegular
  let spacing = Style.Object(
    if gtMobile {
      dict{"right": JsValue.toUnknown(50), "bottom": JsValue.toUnknown(50)}
    } else {
      dict{
        "right": JsValue.toUnknown(24),
        "bottom": JsValue.toUnknown(Numbers.clamp(insets.bottom, 15., 60.) + 15.),
      }
    },
  )
  let pressProps: PressableScale.props = {
    ?testID,
    onPressIn: ?Platform.ios(_ => {
      pressInHapticAt.current = Date.now()
      haptics.tap()
    }),
    onPress: event => {
      onPress->Option.forEach(callback => callback(event))
      let elapsed = Date.now() - pressInHapticAt.current
      if elapsed < minHapticGapMs {
        Timer.setTimeout(haptics.tap, minHapticGapMs - elapsed)->ignore
      } else {
        haptics.tap()
      }
    },
    onLongPress: ?Platform.ios(event => {
      onPress->Option.forEach(callback => callback(event))
      haptics.longPress()
    }),
    targetScale: 0.9,
    style: Style.Array([
      Ui.roundedFull,
      size,
      Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_500)}),
      Ui.alignCenter,
      Ui.justifyCenter,
      style->Option.getOr(Style.Undefined),
    ]),
  }
  // Pressable's open prop forwarding is a foreign ABI. Preserve overrides
  // from that rest object and make the explicit icon the final child.
  let finalProps = JsObject.assignTwo(pressProps, rest, ({children: icon}: PressableScale.props))
  <Reanimated.View
    style={Style.Array([styles.outer, size, spacing, gtMobile ? Style.False : fabTransform])}
  >
    <PressableScale {...finalProps} />
  </Reanimated.View>
}

let \"FABInner" = make
