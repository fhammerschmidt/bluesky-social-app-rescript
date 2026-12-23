module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module Status = DmStatusUi
module Actions = DmMessageActionUi

module LeavePrompt = {
  let make = Prompts.\"LeaveChatPrompt"
}

type props = {convo: Util.convoWithDetails}

let \"ChatEnded" = (props: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let leaveChatPrompt = DmReactionUi.usePromptControl()
  let navigation = AfterReportUi.useNavigation()
  let {currentAccount} = DmEmojiUi.useSession()
  let convo = props.convo
  let isOwner = switch convo.primaryMember {
  | Some(primaryMember) =>
    Some(primaryMember->Profile.did) ===
      currentAccount->Nullable.toOption->Option.map(account => account.did)
  | _ => false
  }

  let {mutate: leaveConvo} = Status.useLeaveConvo(
    convo.view.id,
    {
      onSuccess: () =>
        navigation->AfterReportUi.dispatch(
          AfterReportUi.navigationAction(
            {animation: #pop},
            navigation->AfterReportUi.getState,
            #replace,
          ),
        ),
      onError: e => {
        Status.logError("Failed to leave group chat", {message: e})
        Actions.toastWithOptions(
          l(Lingui.msg({message: "Failed to leave group chat", context: "toast"})),
          {kind: #error},
        )
      },
    },
  )
  React.jsx(
    ChatFooter.\"ChatFooter",
    {
      heading: l(Lingui.msg({message: "This chat has ended"})),
      icon: SvgIconCircleX.\"CircleX_Stroke2_Corner0_Rounded",
      children: isOwner
        ? React.null
        : <>
            <Status.FooterPressable
              accessibilityRole=#button
              hitSlop=Ui.hitSlop10
              style={Style.Array([Status.mxMd])}
              onPress={leaveChatPrompt->ConvoUi.openControl}
            >
              <Ui.Text
                numberOfLines=1.0
                style={Style.Array([
                  Ui.textSm,
                  Ui.fontSemiBold,
                  Ui.leadingSnug,
                  Style.Object(
                    dict{"color": Bindings.JsValue.toUnknown(t.palette->Status.negative500)},
                  ),
                ])}
              >
                {Lingui.trans(Lingui.msg({message: "Leave chat"}))}
              </Ui.Text>
            </Status.FooterPressable>
            <LeavePrompt
              control=leaveChatPrompt
              groupName={(convo->Util.groupDetails).name}
              onConfirm=leaveConvo
            />
          </>,
    },
  )
}

let \"ChatEnded" = React.component(\"ChatEnded")
