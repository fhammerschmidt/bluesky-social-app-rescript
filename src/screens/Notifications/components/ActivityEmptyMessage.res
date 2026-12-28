module Style = NativeStyle
// Bell size relative to the app/system-scaled text size.
let bellEm = 0.875

@react.component
let make = () => {
  let theme = RescriptUi.useTheme()
  let {fonts} = RescriptUi.useAlf()
  let nativeFontScale = RescriptUi.useNativeFontScale()
  let color = RescriptUi.color(theme.atoms.text_contrast_medium)
  let bellSize = NativeApi.roundToNearestPixel(
    RescriptUi.atomFontSize(RescriptUi.textMd) * fonts.scaleMultiplier * nativeFontScale * bellEm,
  )
  let bell = React.jsx(
    SvgIconBell.\"BellPlus_Stroke2_Corner0_Rounded",
    dict{"width": JsValue.toUnknown(bellSize), "fill": JsValue.toUnknown(color)},
  )
  <RescriptUi.Text
    style={Style.Array([
      RescriptUi.textMd,
      RescriptUi.leadingSnug,
      RescriptUi.textCenter,
      Style.Object(dict{"color": JsValue.toUnknown(color)}),
    ])}
  >
    {AppEnv.isWeb
      ? Lingui.trans(
          Lingui.msg({
            message: Lingui.macroElementTemplate`No posts here yet. Click the ${Lingui.Element(
              bell,
            )} bell icon on someone’s profile to keep up with their activity.`,
          }),
        )
      : Lingui.trans(
          Lingui.msg({
            message: Lingui.macroElementTemplate`No posts here yet. Tap the ${Lingui.Element(
              bell,
            )} bell icon on someone’s profile to keep up with their activity.`,
          }),
        )}
  </RescriptUi.Text>
}
