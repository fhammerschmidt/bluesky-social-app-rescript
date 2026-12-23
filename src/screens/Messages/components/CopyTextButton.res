module Style = Bindings.NativeStyle
module Ui = RescriptUi
module View = Bindings.NativeView
module Animation = Bindings.Reanimated
module JsValue = Bindings.JsValue
module TextButton = InviteTextButtonUi
module Lingui = Bindings.Lingui
@module("react-native-reanimated") external zoomIn: Animation.builderSource = "ZoomIn"
@module("react-native-reanimated") external fadeOutUp: Animation.builderSource = "FadeOutUp"
@module("expo-clipboard") external copy: string => promise<unknown> = "setStringAsync"

let \"CopyTextButton" = raw => {
  let children = raw->TextButton.children
  let disabled = raw->TextButton.disabled
  let style = raw->TextButton.style
  let value = raw->TextButton.value
  let onPressProp = raw->TextButton.onPress
  let props = RequestUi.rest(raw, ["children", "disabled", "style", "value", "onPress"])
  let t = Ui.useTheme()
  let (hasBeenCopied, setHasBeenCopied) = BadgeUi.useBoolState(false)
  let isReducedMotionEnabled = Animation.useReducedMotion()
  React.useEffect2(() => {
    if hasBeenCopied {
      let timeout = Bindings.Timer.setTimeout(
        () => setHasBeenCopied(BadgeUi.Value(false)),
        isReducedMotionEnabled ? 2000. : 100.,
      )
      Some(() => Bindings.Timer.clearTimeout(timeout))
    } else {
      None
    }
  }, (hasBeenCopied, isReducedMotionEnabled))
  let onPress = React.useCallback2(evt => {
    copy(value)->ignore
    setHasBeenCopied(BadgeUi.Value(true))
    switch onPressProp {
    | Nullable.Value(f) => f(evt)->ignore
    | _ => ()
    }
  }, (value, onPressProp))
  <View style={Style.Array([Ui.relative])}>
    {hasBeenCopied
      ? <Animation.View
          entering={zoomIn->Animation.duration(100.)}
          exiting={fadeOutUp->Animation.duration(2000.)}
          style={Style.Array([
            Ui.absolute,
            Style.Object(dict{"bottom": JsValue.toUnknown("100%"), "right": JsValue.toUnknown(0.)}),
            Ui.justifyCenter,
            Ui.gapSm,
            Ui.z10,
            TextButton.padBottomSm,
          ])}
          pointerEvents=#none
        >
          <Ui.Text
            style={Style.Array([
              Ui.fontMedium,
              TextButton.textRight,
              Ui.textSm,
              Style.Object(t.atoms.text_contrast_high),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Copied!"}))}
          </Ui.Text>
        </Animation.View>
      : React.null}
    {React.jsx(
      ConvoUi.rawButton,
      dict{
        "color": JsValue.toUnknown("secondary"),
        "disabled": JsValue.toUnknown(disabled),
        "style": JsValue.toUnknown(
          Style.Array([
            Ui.flex1,
            TextButton.justifyBetween,
            Style.Object(dict{"borderRadius": JsValue.toUnknown(10.)}),
            style,
          ]),
        ),
        "onPress": JsValue.toUnknown(onPress),
        ...props,
        "children": JsValue.toUnknown(context =>
          <View style={Style.Array([Ui.flex1, Ui.flexRow, TextButton.justifyBetween, Ui.pMd])}>
            {TextButton.renderChildren(children, context)}
            {JsValue.isTruthy(disabled)
              ? React.null
              : <TextButton.CopyIcon
                  icon={SvgIconSquareBehindSquare4.\"SquareBehindSquare_Stroke2_Corner2_Rounded"}
                  size=#lg
                />}
          </View>
        ),
      },
    )}
  </View>
}

let \"CopyTextButton" = React.component(\"CopyTextButton")
