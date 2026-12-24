module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

// A direct web route displays the original native-only fallback.
let \"InviteScannerScreen" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  <InviteFriendsUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {React.string(l(Lingui.msgTag`Scan QR code`))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.pXl,
        RescriptUi.gapMd,
      ])}
    >
      {React.jsx(
        SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
        dict{
          "size": Bindings.JsValue.toUnknown("xl"),
          "fill": Bindings.JsValue.toUnknown(RescriptUi.color(t.atoms.text_contrast_medium)),
        },
      )}
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textXl, RescriptUi.fontBold, RescriptUi.textCenter])}
      >
        {React.string(l(Lingui.msgTag`Not available on this platform`))}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.textCenter,
          Style.Object(t.atoms.text_contrast_medium),
          Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(320.)}),
        ])}
      >
        {React.string(l(Lingui.msgTag`Please use the Bluesky mobile app to scan a QR code.`))}
      </RescriptUi.Text>
    </Bindings.NativeView>
  </InviteFriendsUi.Screen>
})
