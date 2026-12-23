module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Profile = Bindings.ProfileModeration
module View = Bindings.NativeView
module Menu = ConvoUi
module Actions = DmMessageActionUi

type props = {
  convo: Util.convoWithDetails,
  profile: Profile.view,
  control?: Menu.menuControl,
  currentScreen: AfterReportUi.screen,
  showMarkAsRead?: bool,
  hideTrigger?: bool,
  blockInfo: Menu.blockInfo,
  style?: Style.t,
}

type contentProps = {
  convo: Util.convoWithDetails,
  profile: Profile.view,
  canReport: bool,
  showMarkAsRead: option<bool>,
  blockInfo: Menu.blockInfo,
  leaveConvoControl: BadgeUi.dialogControl,
  reportControl: BadgeUi.dialogControl,
  blockedByListControl: BadgeUi.dialogControl,
}

let \"MenuContent" = (props: contentProps) => {
  let navigation = Menu.useNavigation()
  let l = Lingui.useLingui().translate
  let {mutate: markAsRead} = Menu.useMarkAsRead()
  let {listBlocks, userBlock} = props.blockInfo
  let isBlocking = userBlock->Option.isSome || listBlocks->Array.length > 0
  let isDeletedAccount = PostUi.handle(props.profile) === "missing.invalid"
  let isGroupConvo = props.convo.kind === #group
  let convoId = props.convo.view.id
  let {data: convo} = Menu.useConvoQuery({convoId: convoId})
  let onNavigateToProfile = React.useCallback2(
    () => navigation->Menu.navigate(#Profile, {name: props.profile->Profile.did}),
    (navigation, props.profile->Profile.did),
  )
  let {mutate: muteConvo} = Menu.useMuteConvo(
    convoId,
    {
      onSuccess: data => {
        if data.convo.muted {
          Actions.toast(l(Lingui.msg({message: "Chat muted", context: "toast"})))
        } else {
          Actions.toast(l(Lingui.msg({message: "Chat unmuted", context: "toast"})))
        }
      },
      onError: () =>
        Actions.toastWithOptions(l(Lingui.msg({message: "Could not mute chat"})), {kind: #error}),
    },
  )
  let (queueBlock, queueUnblock) = Menu.useBlockMutationQueue(props.profile)
  let toggleBlock = React.useCallback5(() => {
    if listBlocks->Array.length > 0 {
      props.blockedByListControl->BadgeUi.openDialog
    } else if userBlock->Option.isSome {
      queueUnblock()->ignore
    } else {
      queueBlock()->ignore
    }
  }, (userBlock, listBlocks, props.blockedByListControl, queueBlock, queueUnblock))
  if isDeletedAccount {
    <Menu.Item
      destructive=true
      label={l(Lingui.msg({message: "Leave conversation"}))}
      onPress={props.leaveConvoControl->Menu.openControl}
    >
      <Menu.ItemIcon icon={SvgIconArrowBoxLeft.\"ArrowBoxLeft_Stroke2_Corner0_Rounded"} />
      <Menu.ItemText>{Lingui.trans(Lingui.msg({message: "Leave conversation"}))}</Menu.ItemText>
    </Menu.Item>
  } else {
    let muted = switch convo {
    | Nullable.Value(convo) => convo.muted
    | _ => false
    }
    <>
      <Menu.Group>
        {props.showMarkAsRead->Option.getOr(false)
          ? <Menu.Item
              label={l(Lingui.msg({message: "Mark as read"}))}
              onPress={() => markAsRead({convoId: convoId})}
            >
              <Menu.ItemIcon icon={SvgIconBubble.\"Bubble_Stroke2_Corner2_Rounded"} />
              <Menu.ItemText>{Lingui.trans(Lingui.msg({message: "Mark as read"}))}</Menu.ItemText>
            </Menu.Item>
          : React.null}
        {isGroupConvo
          ? React.null
          : <Menu.Item
              label={l(Lingui.msg({message: "Go to user's profile"}))} onPress=onNavigateToProfile
            >
              <Menu.ItemIcon icon={SvgIconPerson.\"Person_Stroke2_Corner0_Rounded"} />
              <Menu.ItemText>{Lingui.trans(Lingui.msg({message: "Go to profile"}))}</Menu.ItemText>
            </Menu.Item>}
        <Menu.Item
          label={l(Lingui.msg({message: "Mute conversation"}))}
          onPress={() => muteConvo({mute: !muted})}
        >
          <Menu.ItemIcon
            icon={muted
              ? SvgIconSpeaker.\"SpeakerVolumeFull_Stroke2_Corner0_Rounded"
              : SvgIconMute.\"Mute_Stroke2_Corner0_Rounded"}
          />
          <Menu.ItemText>
            {muted
              ? Lingui.trans(Lingui.msg({message: "Unmute conversation"}))
              : Lingui.trans(Lingui.msg({message: "Mute conversation"}))}
          </Menu.ItemText>
        </Menu.Item>
      </Menu.Group>
      {React.jsx(Menu.Divider.make, dict{})}
      <Menu.Group>
        {isGroupConvo
          ? React.null
          : <Menu.Item
              destructive=true
              label={isBlocking
                ? l(Lingui.msg({message: "Unblock account"}))
                : l(Lingui.msg({message: "Block account"}))}
              onPress=toggleBlock
            >
              <Menu.ItemIcon
                icon={isBlocking
                  ? SvgIconPerson.\"PersonCheck_Stroke2_Corner0_Rounded"
                  : SvgIconPerson.\"PersonX_Stroke2_Corner0_Rounded"}
              />
              <Menu.ItemText>
                {React.string(
                  isBlocking
                    ? l(Lingui.msg({message: "Unblock account"}))
                    : l(Lingui.msg({message: "Block account"})),
                )}
              </Menu.ItemText>
            </Menu.Item>}
        {props.canReport
          ? <Menu.Item
              destructive=true
              label={l(Lingui.msg({message: "Report conversation"}))}
              onPress={props.reportControl->Menu.openControl}
            >
              <Menu.ItemIcon icon={SvgIconFlag.\"Flag_Stroke2_Corner0_Rounded"} />
              <Menu.ItemText>
                {Lingui.trans(Lingui.msg({message: "Report conversation"}))}
              </Menu.ItemText>
            </Menu.Item>
          : React.null}
      </Menu.Group>
      {React.jsx(Menu.Divider.make, dict{})}
      <Menu.Group>
        <Menu.Item
          destructive=true
          label={l(Lingui.msg({message: "Leave conversation"}))}
          onPress={props.leaveConvoControl->Menu.openControl}
        >
          <Menu.ItemIcon icon={SvgIconArrowBoxLeft.\"ArrowBoxLeft_Stroke2_Corner0_Rounded"} />
          <Menu.ItemText>{Lingui.trans(Lingui.msg({message: "Leave conversation"}))}</Menu.ItemText>
        </Menu.Item>
      </Menu.Group>
    </>
  }
}

let \"MenuContent" = React.component(\"MenuContent")

let \"ConvoMenu" = (props: props) => {
  let l = Lingui.useLingui().translate
  let queryClient = Menu.useQueryClient()
  let {currentAccount} = DmEmojiUi.useSession()
  let leaveConvoControl = DmReactionUi.usePromptControl()
  let reportControl = DmReactionUi.usePromptControl()
  let blockedByListControl = DmReactionUi.usePromptControl()
  let afterReportControl = DmReactionUi.usePromptControl()
  let {listBlocks} = props.blockInfo
  let reportSubject = Util.getConvoReportSubject(props.convo, Actions.accountDid(currentAccount))
  <>
    <Menu.Root control={props.control}>
      {props.hideTrigger->Option.getOr(false)
        ? React.null
        : <View style={Style.Array([props.style->Option.getOr(Style.Undefined)])}>
            <Menu.Trigger label={l(Lingui.msg({message: "Chat settings"}))}>
              {trigger =>
                React.jsx(
                  Menu.rawButton,
                  dict{
                    "label": trigger.props->Menu.triggerLabel,
                    ...trigger.props,
                    "onPress": JsValue.toUnknown(() => {
                      Bindings.NativeApi.Keyboard.dismiss()
                      Menu.pressTrigger(trigger.props)
                    }),
                    "size": JsValue.toUnknown("small"),
                    "color": JsValue.toUnknown("secondary"),
                    "shape": JsValue.toUnknown("round"),
                    "variant": JsValue.toUnknown("ghost"),
                    "style": JsValue.toUnknown(Style.Array([Menu.transparent])),
                    "children": JsValue.toUnknown(
                      <Menu.ButtonIcon
                        icon={SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"} size=#md
                      />,
                    ),
                  },
                )}
            </Menu.Trigger>
          </View>}
      <Menu.Outer>
        {React.jsx(
          \"MenuContent",
          {
            profile: props.profile,
            showMarkAsRead: props.showMarkAsRead,
            blockInfo: props.blockInfo,
            convo: props.convo,
            canReport: reportSubject !== Null.null,
            leaveConvoControl,
            reportControl,
            blockedByListControl,
          },
        )}
      </Menu.Outer>
    </Menu.Root>
    {React.jsx(
      LeaveConvoPrompt.\"LeaveConvoPrompt",
      {
        control: leaveConvoControl,
        convoId: props.convo.view.id,
        currentScreen: props.currentScreen,
      },
    )}
    {switch reportSubject {
    | Null.Value(subject) =>
      <Menu.ReportDialog
        subject
        control=reportControl
        onAfterSubmit={() => {
          Menu.cacheProfile(queryClient, props.profile)
          afterReportControl->BadgeUi.openDialog
        }}
      />
    | Null.Null => React.null
    }}
    {props.convo.kind === #group
      ? React.jsx(
          AfterReportConversationDialog.\"AfterReportConversationDialog",
          {
            control: afterReportControl,
            currentScreen: props.currentScreen,
            params: {convoId: props.convo.view.id, did: props.profile->Profile.did},
          },
        )
      : React.jsx(
          AfterReportDialog.\"AfterReportDialog",
          {
            control: afterReportControl,
            currentScreen: props.currentScreen,
            params: {convoId: props.convo.view.id, did: props.profile->Profile.did},
          },
        )}
    {React.jsx(
      BlockedByListDialog.\"BlockedByListDialog",
      {control: blockedByListControl, listBlocks},
    )}
  </>
}

let \"ConvoMenu" = React.memo(React.component(\"ConvoMenu"))
