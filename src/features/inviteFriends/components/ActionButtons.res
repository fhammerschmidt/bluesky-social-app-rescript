module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {onShare: unit => unit, onDownload: unit => unit, onScan: unit => unit}

let \"ActionButtons" = React.component(({onShare, onDownload, onScan}: props) => {
  let {translate: l} = Lingui.useLingui()
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.justifyCenter,
      RescriptUi.wFull,
      Style.Object(dict{"gap": Bindings.JsValue.toUnknown(12.)}),
    ])}
  >
    <InviteLinkUi.StackedButton
      label={l(Lingui.msg({message: "Share invite link"}))}
      color=#primary_subtle
      icon=SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"
      onPress=onShare
      style={Style.Array([RescriptUi.flex1])}
    >
      {React.string(l(Lingui.msgTag`Share link`))}
    </InviteLinkUi.StackedButton>
    <InviteLinkUi.StackedButton
      label={l(Lingui.msg({message: "Download invite QR code"}))}
      color=#primary_subtle
      icon=SvgIconDownload.\"Download_Stroke2_Corner0_Rounded"
      onPress=onDownload
      style={Style.Array([RescriptUi.flex1])}
    >
      {React.string(l(Lingui.msgTag`Download`))}
    </InviteLinkUi.StackedButton>
    <InviteLinkUi.StackedButton
      label={l(Lingui.msg({message: "Open QR code scanner"}))}
      color=#primary_subtle
      icon=SvgIconCamera.\"Camera_Stroke2_Corner0_Rounded"
      onPress=onScan
      style={Style.Array([RescriptUi.flex1])}
    >
      {React.string(l(Lingui.msgTag`Scan`))}
    </InviteLinkUi.StackedButton>
  </Bindings.NativeView>
})
