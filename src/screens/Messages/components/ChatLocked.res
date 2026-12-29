module Ui = RescriptUi
module Style = NativeStyle
module Profile = ProfileModeration
module Status = DmStatusUi
module Actions = DmMessageActionUi

module LeavePrompt = {
  let make = Prompts.\"LeaveChatPrompt"
}

type props = {convo: Util.convoWithDetails}

let \"ChatLocked" = (props: props) => {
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
  let isModerationLock = convo->Util.groupDetails->Status.moderationOverride
  let {mutate: lockConvo} = LockConversation.useLockConvo(
    Some(convo.view.id),
    {
      onSuccess: (_, _) =>
        Actions.toast(l(Lingui.msg({message: "Group chat unlocked", context: "toast"}))),
      onError: (reason, _) => {
        let e = JsValue.toUnknown(reason)
        if Status.matchError(e, Status.unlockConvoMethod) === Some(#ConvoLockedByModeration) {
          Actions.toastWithOptions(
            l(Lingui.msg({message: "This chat is locked by a moderation action"})),
            {kind: #error},
          )
        } else {
          Status.logError("Failed to unlock group chat", {message: e})
          Actions.toastWithOptions(
            l(Lingui.msg({message: "Failed to unlock group chat"})),
            {kind: #error},
          )
        }
      },
    },
  )
  let {mutate: leaveConvo} = LeaveConversation.useLeaveConvo(
    Some(convo.view.id),
    {
      onSuccess: _ =>
        navigation->AfterReportUi.dispatch(
          NavigationActions.getMessagesNavigationAction(
            Some({animation: #pop}),
            Some(ReactNavigation.getState(navigation)),
            Some(#replace),
          ),
        ),
      onError: reason => {
        let e = JsValue.toUnknown(reason)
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
      heading: l(Lingui.msg({message: "This chat is locked"})),
      subheading: l(
        isModerationLock
          ? Lingui.msg({message: "This group is locked by a moderation action on the owner"})
          : Lingui.msg({message: "No one can send messages"}),
      ),
      icon: SvgIconLock.\"Lock_Stroke2_Corner0_Rounded",
      children: isOwner
        ? (
            isModerationLock
              ? React.null
              : <Status.FooterPressable
                  accessibilityRole=#button
                  hitSlop=Ui.hitSlop10
                  style={Style.Array([Status.mxMd])}
                  onPress={() => lockConvo({lock: false})}
                >
                  <Ui.Text
                    numberOfLines=1.0
                    style={Style.Array([
                      Ui.textSm,
                      Ui.fontSemiBold,
                      Ui.leadingSnug,
                      Style.Object(t.atoms.text_contrast_high),
                    ])}
                  >
                    {Lingui.trans(Lingui.msg({message: "Unlock chat"}))}
                  </Ui.Text>
                </Status.FooterPressable>
          )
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
                  Style.Object(dict{"color": JsValue.toUnknown(t.palette->Status.negative500)}),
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

let \"ChatLocked" = React.component(\"ChatLocked")

let make = \"ChatLocked"
