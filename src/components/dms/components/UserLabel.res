module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
type props = {message: string}

let \"UserLabel" = ({message}: props) => {
  let t = Ui.useTheme()
  <View style={Style.Array([DmRequestListUi.pxLg, Ui.pySm])}>
    <Ui.Text
      style={Style.Array([Ui.textXs, Ui.fontMedium, Style.Object(t.atoms.text_contrast_high)])}
    >
      {React.string(message)}
    </Ui.Text>
  </View>
}

let \"UserLabel" = React.component(\"UserLabel")
