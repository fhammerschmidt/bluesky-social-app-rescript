module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module U = DmProfilePickerUi
type props = {message: string}

let \"EmptyMemberList" = ({message}: props) => {
  let t = Ui.useTheme()
  <View style={Style.Array([DmStatusUi.pLg, U.pyXl, Ui.alignCenter, Ui.gapMd])}>
    <Ui.Text style={Style.Array([Ui.textSm, U.italic, Style.Object(t.atoms.text_contrast_high)])}>
      {React.string(message)}
    </Ui.Text>
    <Ui.Text style={Style.Array([Ui.textXs, Style.Object(t.atoms->InviteLinkUi.lowContrast)])}>
      {React.string("(╯°□°)╯︵ ┻━┻")}
    </Ui.Text>
  </View>
}

let \"EmptyMemberList" = React.component(\"EmptyMemberList")
