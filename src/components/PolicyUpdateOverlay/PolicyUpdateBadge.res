module Style = NativeStyle
module Ui = RescriptUi

@react.component
let make = () => {
  let theme = Ui.useTheme()
  <NativeView style={Style.Array([Ui.alignStart])}>
    <NativeView
      style={Style.Array([
        Ui.plMd,
        Ui.prLg,
        Ui.pySm,
        Ui.roundedFull,
        Ui.flexRow,
        Ui.alignCenter,
        Ui.gapXs,
        Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette->Ui.primary25)}),
      ])}
    >
      <SplashUi.Logo allowVariants=false fill=theme.palette.primary_600 width=14.0 />
      <Ui.Text
        style={Style.Array([
          Ui.fontSemiBold,
          Style.Object(dict{"color": JsValue.toUnknown(theme.palette.primary_600)}),
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Announcement`)}
      </Ui.Text>
    </NativeView>
  </NativeView>
}
