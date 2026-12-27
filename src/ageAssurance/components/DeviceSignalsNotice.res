module Style = NativeStyle

/** On-device verification shares only an age range, not an exact birthdate. */
@react.component
let make = (~onPressKws) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let click = RescriptUi.createStaticClick(() => onPressKws())
  let components = dict{
    "0": <RescriptUi.TextSlot style={Style.Array([RescriptUi.textSm, RescriptUi.fontBold])} />,
    "1": <RescriptUi.SimpleStaticLinkSlot
      label={translate(Lingui.msgTag`Verify now using KWS`)} to=click.to onPress=click.onPress
    />,
  }
  <RescriptUi.Text
    style={Style.Array([
      RescriptUi.textSm,
      RescriptUi.italic,
      Style.Object(theme.atoms.text_contrast_medium),
    ])}
  >
    {AppEnv.isIos
      ? Lingui.transWithComponents(
          Lingui.msg({
            message: "Sharing your age range reveals only the range associated with your Apple Account – for example, that you’re at least 18. <0>Your exact age and birthday are never shared,</0> and this data never leaves this device. Therefore, it only enables access on this device. Alternatively, <1>you can use our trusted partner, KWS</1>, to complete your verification and enable access on all platforms.",
            comment: "Shown next to the 'Share age range' button when on-device age verification is available. KWS is the name of a third-party verification partner.",
          }),
          components,
        )
      : Lingui.transWithComponents(
          Lingui.msg({
            message: "Sharing your age range reveals only the range associated with your Google Account – for example, that you’re at least 18. <0>Your exact age and birthday are never shared,</0> and this data never leaves this device. Therefore, it only enables access on this device. Alternatively, <1>you can use our trusted partner, KWS</1>, to complete your verification and enable access on all platforms.",
            comment: "Shown next to the 'Share age range' button when on-device age verification is available. KWS is the name of a third-party verification partner.",
          }),
          components,
        )}
  </RescriptUi.Text>
}

let \"DeviceSignalsNotice" = make
