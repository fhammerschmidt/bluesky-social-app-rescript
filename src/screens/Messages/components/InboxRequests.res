module Style = NativeStyle
module Ui = RescriptUi
module S = DmRequestListUi
module Lingui = Bindings.Lingui
type props = {count: float, variant?: string, action?: [#navigate | #push]}
let \"UNREAD_REQUEST_CAP" = S.unreadCap

let \"InboxRequests" = (props: props) => {
  let {count, ?variant, ?action} = props
  let l = Lingui.useLingui().translate
  let unread = count > 0.
  let overflow = count >= \"UNREAD_REQUEST_CAP"
  let label = if !unread {
    l(Lingui.msg({message: "Requests", comment: "Incoming message requests"}))
  } else if overflow {
    l(
      Lingui.msg({
        message: Lingui.macroTemplate`${Lingui.Number(\"UNREAD_REQUEST_CAP" -. 1.)}+ requests`,
        comment: "Displayed when the number of requests exceeds the cap",
      }),
    )
  } else {
    Lingui.pluralText(count, {one: "# request", other: "# requests"})
  }
  switch variant {
  | Some("ghost") =>
    <S.Link
      label
      to="/messages/inbox"
      action
      size=#small
      variant={unread ? #solid : #ghost}
      color={unread ? #primary_subtle : #secondary}
      shape={unread ? #default : #round}
      style={Style.Array([
        Ui.justifyCenter,
        unread ? Style.Array([Ui.gapSm, InviteTextButtonUi.plLg, S.prMd]) : Style.False,
      ])}
    >
      <S.ButtonIcon icon={SvgIconInbox.\"Inbox_Stroke2_Corner2_Rounded"} size=#lg />
      {unread
        ? <S.ButtonText style={Style.Array([Ui.textMd, DmInfoPanelUi.fontBold])}>
            {overflow
              ? React.string(
                  l(
                    Lingui.msg({
                      message: Lingui.macroTemplate`${Lingui.Number(\"UNREAD_REQUEST_CAP" -. 1.)}+`,
                      comment: "Displayed when the number of requests exceeds the cap – for example, 99+ requests",
                    }),
                  ),
                )
              : React.float(count)}
          </S.ButtonText>
        : React.null}
    </S.Link>
  | Some("solid") =>
    <S.Link
      label to="/messages/inbox" action color={unread ? #primary_subtle : #secondary} size=#small
    >
      <S.ButtonIcon icon={SvgIconInbox.\"Inbox_Stroke2_Corner2_Rounded"} />
      <S.ButtonText>{React.string(label)}</S.ButtonText>
    </S.Link>
  | _ => S.undefinedElement
  }
}

let \"InboxRequests" = React.component(\"InboxRequests")

let make = \"InboxRequests"
