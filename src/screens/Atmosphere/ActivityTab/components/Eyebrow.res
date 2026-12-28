module Style = NativeStyle

@react.component
let make = (~icon: TEMPLATE.icon, ~titleText, ~subtitleText=?, ~heading=false, ~testID=?) => {
  let theme = RescriptUi.useTheme()
  let size = AtmosphereActivityConstants.headerAvatarSize
  <NativeView
    ?testID style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm])}
  >
    <NativeView
      style={Style.Array([
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.roundedFull,
        Style.Object(
          dict{
            "width": JsValue.toUnknown(size),
            "height": JsValue.toUnknown(size),
            "backgroundColor": JsValue.toUnknown(theme.palette.primary_50),
          },
        ),
      ])}
    >
      {React.jsx(
        icon,
        dict{"size": JsValue.toUnknown("sm"), "fill": JsValue.toUnknown(theme.palette.primary_500)},
      )}
    </NativeView>
    <NativeView style={Style.Array([RescriptUi.flex1])}>
      <RescriptUi.Text
        role=?{heading ? Some(#heading) : None}
        style={Style.Array([RescriptUi.textSm, RescriptUi.fontSemiBold, RescriptUi.leadingSnug])}
      >
        {titleText}
      </RescriptUi.Text>
      {switch subtitleText {
      | Some(subtitle) if JsValue.isTruthy(subtitle) =>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {subtitle}
        </RescriptUi.Text>
      | _ => ReactElements.undefined
      }}
    </NativeView>
  </NativeView>
}
