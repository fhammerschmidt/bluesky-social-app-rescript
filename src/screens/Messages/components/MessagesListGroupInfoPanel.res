module Panel = DmInfoPanelUi
module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Ui = RescriptUi
module View = Bindings.NativeView

module AddFlow = {
  let make = AddMembersFlow.\"AddMembersFlow"
}

module Lingui = Bindings.Lingui

type props = {convo: Util.convoWithDetails}

let \"MessagesListGroupInfoPanel" = (props: props) => {
  let convo = props.convo
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let moderationOpts = Panel.useModerationOpts()
  let convoId = convo.view.id
  let addMembersControl = BadgeUi.useDialogControl()
  let inviteLinkControl = BadgeUi.useDialogControl()
  let {currentAccount} = Panel.useSession()
  let {mutate: addGroupMembers} = Panel.useAddGroupMembers(
    convoId,
    {
      onSuccess: () => {
        ax->PostUi.metric(
          "groupchat:owner:inviteMember",
          dict{"convoId": JsValue.toUnknown(convoId)},
        )
        addMembersControl->BadgeUi.close
      },
      onError: e => {
        DmStatusUi.logError("Failed to add group chat members", {message: e})
        DmMessageActionUi.toastWithOptions(
          l(GetAddGroupMembersErrorMessage.getAddGroupMembersErrorMessage(e)),
          {kind: #error},
        )
      },
    },
  )
  let currentDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let isOwner = convo.primaryMember->Option.map(Profile.did) === currentDid
  let details = convo->Panel.groupDetails
  let isJoinLinkEnabled =
    isOwner ||
    details.joinLink
    ->Nullable.toOption
    ->Option.map(link => link.enabledStatus == "enabled")
    ->Option.getOr(false)
  let members =
    convo
    ->Panel.members
    ->Nullable.toOption
    ->Option.getOr([])
    ->Array.filter(profile => Some(profile->Profile.did) !== currentDid)
  let names = switch members->Array.length {
  | 0 => None
  | 1 =>
    Some(
      Lingui.trans(
        Lingui.msgTag`New chat with ${Lingui.Text(
          CreateSanitizedDisplayName.createSanitizedDisplayName(
            members->Array.getUnsafe(0),
            None,
            Nullable.undefined,
          ),
        )}`,
      ),
    )
  | 2 =>
    Some(
      Lingui.trans(
        Lingui.msgTag`New chat with ${Lingui.Text(
          CreateSanitizedDisplayName.createSanitizedDisplayName(
            members->Array.getUnsafe(0),
            None,
            Nullable.undefined,
          ),
        )} and ${Lingui.Text(
          CreateSanitizedDisplayName.createSanitizedDisplayName(
            members->Array.getUnsafe(1),
            None,
            Nullable.undefined,
          ),
        )}`,
      ),
    )
  | _ =>
    let memberCount = details.memberCount -. 2.0
    Some(
      Lingui.trans(
        Lingui.msgTag`New chat with ${Lingui.Text(
          CreateSanitizedDisplayName.createSanitizedDisplayName(
            members->Array.getUnsafe(0),
            None,
            Nullable.undefined,
          ),
        )}, ${Lingui.Text(
          CreateSanitizedDisplayName.createSanitizedDisplayName(
            members->Array.getUnsafe(1),
            None,
            Nullable.undefined,
          ),
        )}, and ${Lingui.Text(
          Lingui.pluralText(memberCount, {one: "{memberCount} more", other: "{memberCount} more"}),
        )}.`,
      ),
    )
  }
  let isLocked = details.lockStatus != "unlocked"
  let showButtons = !isLocked && (isOwner || isJoinLinkEnabled)
  <>
    <View style={Style.Array([Ui.alignCenter, Ui.justifyCenter])}>
      {React.jsx(
        AvatarBubbles.\"AvatarBubbles",
        {AvatarBubbles.animate: true, profiles: convo.members},
      )}
      {switch details.name {
      | Nullable.Value(name) if JsValue.isTruthy(name) =>
        <Ui.Text
          style={Style.Array([
            Panel.text2xl,
            Panel.fontBold,
            Panel.mtLg,
            Panel.pxXl,
            Ui.textCenter,
          ])}
          emoji=true
        >
          {React.string(name)}
        </Ui.Text>
      | _ => React.null
      }}
      {switch names {
      | Some(names) =>
        <Ui.Text
          style={Style.Array([
            Panel.pxLg,
            Panel.mtXs,
            Ui.textCenter,
            Ui.textSm,
            Style.Object(t.atoms.text_contrast_high),
            showButtons ? Style.Null : Panel.mb4xl,
          ])}
          emoji=true
        >
          {names}
        </Ui.Text>
      | None => React.null
      }}
      {if showButtons {
        <View
          style={Style.Array([
            Ui.flexRow,
            Ui.alignCenter,
            Ui.justifyCenter,
            Ui.gapSm,
            Panel.mtLg,
            Panel.mb4xl,
          ])}
        >
          {if isOwner {
            <Panel.Button
              color=#secondary
              size=#small
              label={l(Lingui.msg({message: "Click here to add people to this group chat"}))}
              onPress={() => addMembersControl->BadgeUi.openDialog}
            >
              <ChatInviteUi.ButtonIcon icon=SvgIconPerson.\"PersonPlus_Stroke2_Corner0_Rounded" />
              <BadgeUi.ButtonText>
                {Lingui.trans(Lingui.msg({message: "Add people"}))}
              </BadgeUi.ButtonText>
            </Panel.Button>
          } else {
            React.null
          }}
          {if isJoinLinkEnabled {
            <Panel.Button
              color=#secondary
              size=#small
              label={isOwner
                ? l(
                    Lingui.msg({
                      message: "Click here to create or manage an invite link for this group chat",
                    }),
                  )
                : l(
                    Lingui.msg({message: "Click here to view the invite link for this group chat"}),
                  )}
              onPress={inviteLinkControl->Panel.rawOpen}
            >
              <ChatInviteUi.ButtonIcon icon=SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded" />
              <BadgeUi.ButtonText>
                {Lingui.trans(Lingui.msg({message: "Invite link"}))}
              </BadgeUi.ButtonText>
            </Panel.Button>
          } else {
            React.null
          }}
        </View>
      } else {
        React.null
      }}
    </View>
    {switch (convo.primaryMember, moderationOpts) {
    | (Some(owner), Nullable.Value(moderationOpts)) =>
      React.jsx(
        InviteLinkDialog.\"InviteLinkDialog",
        {convo, owner, moderationOpts, isOwner, control: inviteLinkControl},
      )
    | _ => React.null
    }}
    <Panel.DialogOuter
      control=addMembersControl testID="addChatMembersDialog" nativeOptions={{fullHeight: true}}
    >
      {React.jsx(AfterReportUi.Handle.make, dict{})}
      <AddFlow
        convo
        title={l(Lingui.msg({message: "Add people"}))}
        onAddMembers={(members, profiles) => addGroupMembers({members, profiles})}
      />
    </Panel.DialogOuter>
  </>
}

let \"MessagesListGroupInfoPanel" = React.component(\"MessagesListGroupInfoPanel")
