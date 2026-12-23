module Lingui = Bindings.Lingui

type props = {chatControl: BadgeUi.dialogControl, chatRequestControl: BadgeUi.dialogControl}

let \"ChatNotificationDialogs" = React.component(({chatControl, chatRequestControl}: props) => <>
  <NotificationPreferencesUi.Dialog
    control=chatControl
    name=#chat
    icon=SvgIconMessage.\"Message_Stroke2_Corner0_Rounded"
    titleText={Lingui.trans(Lingui.msg({message: "New messages"}))}
    subtitleText={Lingui.trans(
      Lingui.msg({message: "Get notifications when people send you messages."}),
    )}
    allowDisableInApp=false
  />
  <NotificationPreferencesUi.Dialog
    control=chatRequestControl
    name=#chatRequest
    icon=SvgIconEnvelope.\"Envelope_Stroke2_Corner2_Rounded"
    titleText={Lingui.trans(Lingui.msg({message: "New message requests"}))}
    subtitleText={Lingui.trans(
      Lingui.msg({message: "Get notifications when people send you message requests."}),
    )}
    allowDisableInApp=false
  />
</>)

let make = \"ChatNotificationDialogs"
