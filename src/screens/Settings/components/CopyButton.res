module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Animation = Bindings.Reanimated
module JsValue = Bindings.JsValue

let \"CopyButton" = React.component(raw => {
  let style = InviteTextButtonUi.style(raw)
  let value = InviteTextButtonUi.value(raw)
  let onPressProp = InviteTextButtonUi.onPress(raw)
  let props = Bindings.JsObject.omitOwnEnumerable(raw, ["style", "value", "onPress"])
  let (hasBeenCopied, setHasBeenCopied) = Bindings.ReactState.useBoolState(false)
  let t = RescriptUi.useTheme()
  let isReducedMotionEnabled = Animation.useReducedMotion()
  React.useEffect2(() => {
    if hasBeenCopied {
      let timeout = Bindings.Timer.setTimeout(
        () => setHasBeenCopied(false),
        isReducedMotionEnabled ? 2000. : 100.,
      )
      Some(() => Bindings.Timer.clearTimeout(timeout))
    } else {
      None
    }
  }, (hasBeenCopied, isReducedMotionEnabled))
  let onPress = React.useCallback2(evt => {
    Bindings.ExpoClipboard.setStringAsync(value)->ignore
    setHasBeenCopied(true)
    switch onPressProp {
    | Nullable.Value(f) => f(evt)->ignore
    | _ => ()
    }
  }, (value, onPressProp))
  <Bindings.NativeView style={Style.Array([RescriptUi.relative])}>
    {hasBeenCopied
      ? <Animation.View
          entering={Animation.zoomIn->Animation.duration(100.)}
          exiting={Animation.fadeOutUp->Animation.duration(2000.)}
          style={Style.Array([
            RescriptUi.absolute,
            Style.Object(dict{"bottom": JsValue.toUnknown("100%"), "right": JsValue.toUnknown(0.)}),
            RescriptUi.justifyCenter,
            RescriptUi.gapSm,
            RescriptUi.z10,
            InviteTextButtonUi.padBottomSm,
          ])}
          pointerEvents=#none
        >
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.fontMedium,
              InviteTextButtonUi.textRight,
              RescriptUi.textSm,
              Style.Object(t.atoms.text_contrast_high),
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Copied!"}))}
          </RescriptUi.Text>
        </Animation.View>
      : React.null}
    {React.jsx(
      ConvoUi.rawButton,
      dict{
        "style": JsValue.toUnknown(
          Style.Array([RescriptUi.flex1, InviteTextButtonUi.justifyBetween, style]),
        ),
        "onPress": JsValue.toUnknown(onPress),
        ...props,
      },
    )}
  </Bindings.NativeView>
})
