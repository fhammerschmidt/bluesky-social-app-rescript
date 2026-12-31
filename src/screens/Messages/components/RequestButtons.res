module Request = RequestUi
module Menu = ConvoUi
module Profile = ProfileModeration
module Actions = DmMessageActionUi
module ButtonText = BadgeUi.ButtonText

let \"RejectMenu" = (raw: Request.rawProps) => {
  let convo = raw->Request.convoDetails
  let profile = raw->Request.profile
  let size = raw->Request.size->Option.getOr("small")
  let color = raw->Request.color->Option.getOr("secondary")
  let label = raw->Request.label
  let icon = raw->Request.icon->Option.getOr(false)
  let showDeleteConvo = raw->Request.showDelete
  let currentScreen = raw->Request.screen
  let props = Request.rest(
    raw,
    ["convo", "profile", "size", "color", "label", "icon", "showDeleteConvo", "currentScreen"],
  )
  let l = Lingui.useLingui().translate
  let {currentAccount} = DmEmojiUi.useSession()
  let shadowedProfile = ConvoHeaderUi.useProfileShadow(profile)
  let navigation = AfterReportUi.useNavigation()
  let queryClient = ReactQuery.useQueryClient()
  let {mutate: leaveConvo} = LeaveConversation.useLeaveConvo(
    Some(convo.view.id),
    {
      onMutate: () => {
        if currentScreen === #conversation {
          navigation->AfterReportUi.dispatch(Request.stackPop())
        }
      },
      onError: _ =>
        Actions.toastWithOptions(
          l(Lingui.msg({context: "toast", message: "Failed to delete chat"})),
          {kind: #error},
        ),
    },
  )
  let (queueBlock, _) = Menu.useBlockMutationQueue(shadowedProfile)
  let onPressDelete = React.useCallback2(() => {
    Actions.toastWithOptions(
      l(Lingui.msg({context: "toast", message: "Chat deleted"})),
      {kind: #success},
    )
    leaveConvo()
  }, (leaveConvo, l))
  let onPressBlock = React.useCallback3(() => {
    Actions.toastWithOptions(
      l(Lingui.msg({context: "toast", message: "Account blocked"})),
      {kind: #success},
    )
    queueBlock()->ignore
    leaveConvo()
  }, (queueBlock, leaveConvo, l))
  let reportControl = BadgeUi.useDialogControl()
  let blockOrDeleteControl = BadgeUi.useDialogControl()
  let reportSubject = Util.getConvoReportSubject(
    convo,
    currentAccount->Nullable.toOption->Option.map(account => account.did),
  )
  <>
    <Request.Root>
      <Menu.Trigger label={l(Lingui.msg({message: "Reject chat request"}))}>
        {trigger =>
          React.jsxs(
            Menu.rawButton,
            dict{
              ...trigger.props,
              ...props,
              "label": trigger.props->Menu.triggerLabel,
              "color": JsValue.toUnknown(color),
              "size": JsValue.toUnknown(size),
              "children": JsValue.toUnknown(
                React.array([
                  icon
                    ? <Request.ButtonIcon icon={SvgIconFlag.\"Flag_Stroke2_Corner0_Rounded"} />
                    : React.null,
                  <ButtonText>
                    {switch label {
                    | Some(label) if label !== "" => React.string(label)
                    | _ =>
                      Lingui.trans(
                        Lingui.msg({
                          message: "Reject",
                          comment: "Reject a chat request, this opens a menu with options",
                        }),
                      )
                    }}
                  </ButtonText>,
                ]),
              ),
            },
          )}
      </Menu.Trigger>
      <Request.Outer showCancel=true>
        <Menu.Group>
          {showDeleteConvo->Option.getOr(false)
            ? <Menu.Item
                label={l(Lingui.msg({message: "Delete conversation"}))} onPress=onPressDelete
              >
                <Menu.ItemText>
                  {Lingui.trans(Lingui.msg({message: "Delete conversation"}))}
                </Menu.ItemText>
                <Menu.ItemIcon icon={SvgIconCircleX.\"CircleX_Stroke2_Corner0_Rounded"} />
              </Menu.Item>
            : React.null}
          <Menu.Item label={l(Lingui.msg({message: "Block account"}))} onPress=onPressBlock>
            <Menu.ItemText>{Lingui.trans(Lingui.msg({message: "Block account"}))}</Menu.ItemText>
            <Menu.ItemIcon icon={SvgIconPerson.\"PersonX_Stroke2_Corner0_Rounded"} />
          </Menu.Item>
          <Menu.Item
            label={l(Lingui.msg({message: "Report conversation"}))}
            onPress={reportControl->Menu.openControl}
          >
            <Menu.ItemText>
              {Lingui.trans(Lingui.msg({message: "Report conversation"}))}
            </Menu.ItemText>
            <Menu.ItemIcon icon={SvgIconFlag.\"Flag_Stroke2_Corner0_Rounded"} />
          </Menu.Item>
        </Menu.Group>
      </Request.Outer>
    </Request.Root>
    {switch reportSubject {
    | Null.Value(subject) =>
      <ReportDialog
        subject
        control=reportControl
        onAfterSubmit={_ => {
          UnstableProfileCache.unstableCacheProfileView(queryClient, profile)
          blockOrDeleteControl->BadgeUi.openDialog
        }}
      />
    | _ => React.null
    }}
    {convo.kind === #group
      ? React.jsx(
          AfterReportConversationDialog.\"AfterReportConversationDialog",
          {
            control: blockOrDeleteControl,
            currentScreen,
            params: {convoId: convo.view.id, did: profile->Profile.did},
          },
        )
      : React.jsx(
          AfterReportDialog.\"AfterReportDialog",
          {
            control: blockOrDeleteControl,
            currentScreen,
            params: {convoId: convo.view.id, did: profile->Profile.did},
          },
        )}
  </>
}

let \"RejectMenu" = React.component(\"RejectMenu")

let \"AcceptChatButton" = (raw: Request.rawProps) => {
  let convo = raw->Request.convoView
  let size = raw->Request.size->Option.getOr("small")
  let color = raw->Request.color->Option.getOr("primary")
  let label = raw->Request.label
  let icon = raw->Request.icon->Option.getOr(false)
  let currentScreen = raw->Request.screen
  let onAcceptConvo = raw->Request.onAccept
  let props = Request.rest(
    raw,
    ["convo", "size", "color", "label", "icon", "currentScreen", "onAcceptConvo"],
  )
  let l = Lingui.useLingui().translate
  let queryClient = ReactQuery.useQueryClient()
  let navigation = AfterReportUi.useNavigation()
  let {needsEmailVerification} = EmailVerification.useEmail()
  let emailDialogControl = GlobalDialogControls.useEmailDialogControl()
  let {mutate: acceptConvo, isPending} = AcceptConversation.useAcceptConversation(
    convo.id,
    {
      onMutate: () => {
        onAcceptConvo->Option.forEach(f => f())
        if currentScreen === #list {
          ConversationQueries.precacheConvoQuery(
            queryClient,
            GroupChatQueryTypes.acceptedConvo(convo),
          )
          navigation->Request.navigate(
            #MessagesConversation,
            {conversation: convo.id, accept: true},
          )
        }
      },
      onError: _ =>
        Actions.toastWithOptions(
          l(Lingui.msg({context: "toast", message: "Failed to accept chat"})),
          {kind: #error},
        ),
    },
  )
  let onPressAccept = React.useCallback3(() => {
    if needsEmailVerification {
      emailDialogControl.open_(
        EmailDialogTypes.Verify({
          instructions: [
            React.jsxKeyed(
              Lingui.transComponent,
              Lingui.msg({
                message: "Before you can accept this chat request, you must first verify your email.",
              }),
              ~key="request-btn",
              (),
            ),
          ],
        }),
      )
    } else {
      acceptConvo()
    }
  }, (acceptConvo, needsEmailVerification, emailDialogControl))
  let iconElement = isPending
    ? <Request.ButtonIcon icon=DmStatusUi.loaderIcon />
    : icon
    ? <Request.ButtonIcon icon={SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"} />
    : React.null
  React.jsxs(
    Menu.rawButton,
    dict{
      ...props,
      "label": JsValue.toUnknown(
        switch label {
        | Some(label) if label !== "" => label
        | _ => l(Lingui.msg({message: "Accept chat request"}))
        },
      ),
      "size": JsValue.toUnknown(size),
      "color": JsValue.toUnknown(color),
      "onPress": JsValue.toUnknown(onPressAccept),
      "children": JsValue.toUnknown(
        React.array([
          iconElement,
          <ButtonText>
            {switch label {
            | Some(label) if label !== "" => React.string(label)
            | _ => Lingui.trans(Lingui.msg({message: "Accept", comment: "Accept a chat request"}))
            }}
          </ButtonText>,
        ]),
      ),
    },
  )
}

let \"AcceptChatButton" = React.component(\"AcceptChatButton")

let \"DeleteChatButton" = (raw: Request.rawProps) => {
  let convo = raw->Request.convoView
  let size = raw->Request.size->Option.getOr("small")
  let color = raw->Request.color->Option.getOr("secondary")
  let label = raw->Request.label
  let icon = raw->Request.icon->Option.getOr(false)
  let currentScreen = raw->Request.screen
  let props = Request.rest(raw, ["convo", "size", "color", "label", "icon", "currentScreen"])
  let l = Lingui.useLingui().translate
  let navigation = AfterReportUi.useNavigation()
  let {mutate: leaveConvo} = LeaveConversation.useLeaveConvo(
    Some(convo.id),
    {
      onMutate: () => {
        if currentScreen === #conversation {
          navigation->AfterReportUi.dispatch(Request.stackPop())
        }
      },
      onError: _ =>
        Actions.toastWithOptions(
          l(Lingui.msg({context: "toast", message: "Failed to delete chat"})),
          {kind: #error},
        ),
    },
  )
  let onPressDelete = React.useCallback2(() => {
    Actions.toastWithOptions(
      l(Lingui.msg({context: "toast", message: "Chat deleted"})),
      {kind: #success},
    )
    leaveConvo()
  }, (leaveConvo, l))
  React.jsxs(
    Menu.rawButton,
    dict{
      "label": JsValue.toUnknown(
        switch label {
        | Some(label) if label !== "" => label
        | _ => l(Lingui.msg({message: "Delete chat"}))
        },
      ),
      "size": JsValue.toUnknown(size),
      "color": JsValue.toUnknown(color),
      "onPress": JsValue.toUnknown(onPressDelete),
      ...props,
      "children": JsValue.toUnknown(
        React.array([
          icon
            ? <Request.ButtonIcon
                icon={SvgIconArrowBoxLeft.\"ArrowBoxLeft_Stroke2_Corner0_Rounded"}
              />
            : React.null,
          <ButtonText>
            {switch label {
            | Some(label) if label !== "" => React.string(label)
            | _ => Lingui.trans(Lingui.msg({message: "Delete chat"}))
            }}
          </ButtonText>,
        ]),
      ),
    },
  )
}

let \"DeleteChatButton" = React.component(\"DeleteChatButton")
