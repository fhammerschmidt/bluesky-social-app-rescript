module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Invite = ChatInviteUi
module View = Bindings.NativeView
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue

type props = {style?: Style.t}

let \"Unavailable" = (props: props) => {
  let t = Ui.useTheme()
  let {hasFixedHeight} = ChatInviteContext.useChatInvite()
  <View
    style={Style.Array([
      Ui.flexRow,
      Ui.alignCenter,
      Ui.justifyCenter,
      Ui.gapXs,
      props.style->Option.getOr(Style.Undefined),
    ])}
  >
    {React.jsx(
      SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
      dict{
        "size": JsValue.toUnknown("md"),
        "fill": JsValue.toUnknown(t.atoms.text_contrast_medium->Ui.color),
      },
    )}
    <Invite.Text
      style={Style.Array([Ui.textSm, Ui.fontMedium, Style.Object(t.atoms.text_contrast_medium)])}
      allowFontScaling={!hasFixedHeight}
    >
      {Lingui.trans(Lingui.msg({message: "Chat invite link no longer available"}))}
    </Invite.Text>
  </View>
}

let \"Unavailable" = React.component(\"Unavailable")
