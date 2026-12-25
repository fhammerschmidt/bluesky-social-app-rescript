module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue

type props<'event, 'result> = {
  icon: React.component<Bindings.NativeSvg.props>,
  iconStyle?: Style.t,
  label: string,
  onPress?: 'event => 'result,
  testID?: string,
}

@get external iconStyleValue: props<'event, 'result> => Style.t = "iconStyle"
type styles = {root: Style.t, inner: Style.t, pressed: Style.t}

let styles: styles = Bindings.NativeApi.StyleSheet.create({
  root: Style.Object(
    dict{
      "width": JsValue.toUnknown(32),
      "height": JsValue.toUnknown(32),
      "borderRadius": JsValue.toUnknown(16),
      "overflow": JsValue.toUnknown("hidden"),
    },
  ),
  inner: Style.Object(
    dict{
      "flex": JsValue.toUnknown(1),
      "alignItems": JsValue.toUnknown("center"),
      "justifyContent": JsValue.toUnknown("center"),
      "backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.5)"),
    },
  ),
  pressed: Style.Object(dict{"opacity": JsValue.toUnknown(0.85)}),
})

let \"CircleChromeButton" = React.component(@directive("'use memo'") (
  props: props<'event, 'result>,
) => {
  let icon = props.icon
  let iconStyle = iconStyleValue(props)
  let label = props.label
  let onPress = props.onPress
  let testID = props.testID
  let rest = Bindings.JsObject.omitOwnEnumerable(
    props,
    ["icon", "iconStyle", "label", "onPress", "testID"],
  )
  let style = (state: Bindings.NativePressable.pressedState) => Style.Array([
    styles.root,
    state.pressed ? styles.pressed : Style.False,
  ])
  React.jsx(
    Bindings.NativePressable.raw,
    dict{
      ...rest,
      "accessibilityRole": JsValue.toUnknown("button"),
      "accessibilityLabel": JsValue.toUnknown(label),
      "accessibilityHint": JsValue.toUnknown(""),
      "hitSlop": JsValue.toUnknown(RescriptUi.hitSlop20),
      "onPress": JsValue.toUnknown(onPress),
      "testID": JsValue.toUnknown(testID),
      "style": JsValue.toUnknown(style),
      "children": JsValue.toUnknown(
        <Bindings.ExpoBlur.Content intensity=20. tint=#dark style=styles.inner>
          {React.jsx(
            icon,
            dict{
              "width": JsValue.toUnknown(18),
              "fill": JsValue.toUnknown("#fff"),
              "style": JsValue.toUnknown(iconStyle),
            },
          )}
        </Bindings.ExpoBlur.Content>,
      ),
    },
  )
})

let make = \"CircleChromeButton"
