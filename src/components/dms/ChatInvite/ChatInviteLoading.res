module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Invite = ChatInviteUi
module View = Bindings.NativeView

type props = {style?: Style.t}

let \"Loading" = (props: props) => {
  let t = Ui.useTheme()
  <View
    style={Style.Array([
      Ui.alignCenter,
      Ui.justifyCenter,
      props.style->Option.getOr(Style.Undefined),
    ])}
  >
    <Invite.Loader size=#md fill={t.atoms.text->Ui.color} />
  </View>
}

let \"Loading" = React.component(\"Loading")
