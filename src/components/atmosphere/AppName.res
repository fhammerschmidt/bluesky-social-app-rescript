module Style = NativeStyle

@module("#/components/icons/common") @scope("sizes") external iconSizeXs: float = "xs"
let inlineIconOffset = 1.5

module Inline = {
  @react.component
  let make = (
    ~app: AtmosphereProviders.provider,
    ~color=?,
    ~size=#sm,
    ~allowFontScaling=true,
    ~children,
  ) => {
    let theme = RescriptUi.useTheme()
    let textColor = color->Option.getOr(RescriptUi.color(theme.atoms.text_contrast_medium))
    let {fonts} = RescriptUi.useAlf()
    let nativeFontScale = RescriptUi.useNativeFontScale()
    let textSize = size === #xs ? RescriptUi.textXs : RescriptUi.textSm
    let sizeRatio = RescriptUi.atomFontSize(textSize) / RescriptUi.atomFontSize(RescriptUi.textSm)
    let scaleMultiplier =
      (allowFontScaling ? fonts.scaleMultiplier * nativeFontScale : 1.0) * sizeRatio
    let iconSize = NativeApi.roundToNearestPixel(iconSizeXs * scaleMultiplier)
    <RescriptUi.Text
      allowFontScaling
      style={Style.Array([
        textSize,
        RescriptUi.fontSemiBold,
        Style.Object(dict{"color": JsValue.toUnknown(textColor)}),
      ])}
    >
      {React.jsx(
        app.icon,
        dict{
          "width": JsValue.toUnknown(iconSize),
          "fill": JsValue.toUnknown(textColor),
          "style": JsValue.toUnknown(
            dict{
              "transform": JsValue.toUnknown([{"translateY": inlineIconOffset * scaleMultiplier}]),
            },
          ),
        },
      )}
      {React.string("\u00a0")}
      {children}
    </RescriptUi.Text>
  }
}

let make = Inline.make
let \"AppName" = make

module ActionRow = {
  @react.component
  let make = (~providerId=?, ~color=?) =>
    switch AtmosphereProviders.getAtmosphereProvider(providerId) {
    | None => React.null
    | Some(provider) =>
      <NativeView pointerEvents=#none>
        <Inline app=provider ?color>{React.string(provider.name)}</Inline>
      </NativeView>
    }
}

let \"ActionRowAppName" = ActionRow.make
