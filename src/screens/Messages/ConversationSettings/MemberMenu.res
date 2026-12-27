module Style = NativeStyle

type role = [#owner | #standard]

type props = {
  convo: Util.convoWithDetails,
  profile: ProfileModeration.view,
  displayName: string,
  @as("type") role: role,
  isOwner: bool,
}

type navigationParams = {conversation: string}

@send
external navigateConversation: (
  ConvoUi.navigation,
  [#MessagesConversation],
  navigationParams,
) => unit = "navigate"

@get external isMenuOpen: BadgeUi.dialogControl => bool = "isOpen"
@module("#/alf") @scope("atoms") external paddingSmall: Style.t = "p_sm"

type logDetails = {message: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logDetails) => unit = "error"

module StatusBadgeView = {
  let make = StatusBadge.\"StatusBadge"
}

module RemovePrompt = {
  let make = Prompts.\"RemoveMemberPrompt"
}

module BlockDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    profile: ProfileModeration.view,
    onBlock: unit => promise<unit>,
    currentConvoId: string,
  }

  @module("#/components/moderation/BlockDialog")
  external make: React.component<props> = "BlockDialog"
}

let memberLabel = (l, role) =>
  role == #owner ? l(Lingui.msg({message: "Admin"})) : l(Lingui.msg({message: "Invited"}))

let isBlocking = profile =>
  ProfileModeration.viewer(profile)
  ->Nullable.toOption
  ->Option.mapOr(false, viewer => JsValue.isTruthy(ProfileModeration.blocking(viewer)))

@react.componentWithProps
let \"MemberMenu" = ({convo, profile, displayName, role, isOwner}: props) => {
  let navigation = ConvoUi.useNavigation()
  let theme = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let requireEmailVerification = DmEmailVerification.useRequireEmailVerification()
  let blockMemberPrompt = DmReactionUi.usePromptControl()
  let removeMemberPrompt = DmReactionUi.usePromptControl()
  let (menuDidOpen, setMenuDidOpen) = React.useState(() => false)
  let convoAvailability = GetConvoAvailability.useGetConvoAvailabilityQuery(
    ProfileModeration.did(profile),
    Some({enabled: menuDidOpen}),
  ).data
  let {mutate: initiateConvo} = GetConvoForMembers.useGetConvoForMembers({
    onSuccess: ({convo}) => {
      ax->PostUi.metric("chat:open", dict{"logContext": JsValue.toUnknown("ConvoSettings")})
      navigation->navigateConversation(#MessagesConversation, {conversation: convo.id})
    },
    onError: _ =>
      DmMessageActionUi.toastWithOptions(
        l(Lingui.msg({message: "Failed to create conversation"})),
        {kind: #error},
      ),
  })
  let convoId = convo.view.id
  let {mutate: removeMembers} = RemoveFromGroup.useRemoveFromGroupChat(
    Some(convoId),
    {
      onSuccess: _ =>
        ax->PostUi.metric(
          "groupchat:owner:kickMember",
          dict{"convoId": JsValue.toUnknown(convoId)},
        ),
      onError: error => {
        logError("Failed to remove group chat member", {message: error})
        DmMessageActionUi.toastWithOptions(
          l(Lingui.msg({message: "Failed to remove group chat member"})),
          {kind: #error},
        )
      },
    },
  )
  let (queueBlock, queueUnblock) = ConvoUi.useBlockMutationQueue(profile)
  let messageMember = () =>
    switch convoAvailability {
    | Nullable.Value({canChat: true, ?convo}) =>
      switch convo {
      | Some(convo) =>
        ax->PostUi.metric("chat:open", dict{"logContext": JsValue.toUnknown("ConvoSettings")})
        navigation->navigateConversation(#MessagesConversation, {conversation: convo.id})
      | None =>
        ax->PostUi.metric("chat:create", dict{"logContext": JsValue.toUnknown("ConvoSettings")})
        initiateConvo([ProfileModeration.did(profile)])
      }
    | _ => ()
    }
  let handleMessageMember = requireEmailVerification(
    messageMember,
    {
      instructions: [
        React.jsxKeyed(
          Lingui.transComponent,
          Lingui.msg({
            message: "Before you can message another user, you must first verify your email.",
          }),
          ~key="message",
          (),
        ),
      ],
    },
  )
  let reportFailure = (message, error) => {
    if (
      switch error {
      | JsPromise.Null | Undefined => true
      | _ => JsPromise.rawName(error) !== Nullable.make("AbortError")
      }
    ) {
      logError(message, {message: error})
      DmMessageActionUi.toastWithOptions(
        l(Lingui.msg({message: `There was an issue! ${JsPromise.rawToString(error)}`})),
        {kind: #error},
      )
    }
  }
  let handleBlockMember = () => {
    if isBlocking(profile) {
      NativeControl.createAwaitGuard(
        _ => queueUnblock(),
        () =>
          DmMessageActionUi.toast(l(Lingui.msg({message: "Account unblocked", context: "toast"}))),
        reportFailure("Failed to unblock account", _),
      )()
    } else {
      NativeControl.createAwaitGuard(
        _ => queueBlock(),
        () =>
          DmMessageActionUi.toast(l(Lingui.msg({message: "Account blocked", context: "toast"}))),
        reportFailure("Failed to block account", _),
      )()
    }
  }
  let canMessageMember = Util.canBeMessaged(profile)
  <>
    <ConvoUi.Root>
      <ConvoUi.Trigger
        label={l(Lingui.msg({message: `Open chat member options for ${displayName}`}))}
      >
        {({props: trigger, state, control}: DmEmojiUi.triggerChild) => {
          let isActive = state.hovered || state.pressed || isMenuOpen(control)
          let triggerProps = dict{
            ...trigger,
            "onPress": JsValue.toUnknown(() => {
              setMenuDidOpen(_ => true)
              ConvoUi.pressTrigger(trigger)
            }),
          }
          let activeStyle = isActive
            ? Style.Object(
                dict{"backgroundColor": JsValue.toUnknown(RescriptUi.contrast0(theme.palette))},
              )
            : Style.Null
          switch role {
          | #owner =>
            <StatusBadgeView
              label={memberLabel(l, role)}
              pressableProps=triggerProps
              style={Style.Array([activeStyle])}
            />
          | #standard =>
            React.jsx(
              NativePressable.raw,
              dict{
                ...triggerProps,
                "style": JsValue.toUnknown(
                  Style.Array([RescriptUi.roundedFull, paddingSmall, activeStyle]),
                ),
                "children": JsValue.toUnknown(
                  React.jsx(
                    SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded",
                    dict{
                      "style": JsValue.toUnknown(
                        Style.Array([Style.Object(theme.atoms.text_contrast_medium)]),
                      ),
                      "size": JsValue.toUnknown("md"),
                    },
                  ),
                ),
              },
            )
          }
        }}
      </ConvoUi.Trigger>
      <ConvoUi.Outer>
        <ConvoUi.Group>
          <ConvoUi.Item
            label={l(Lingui.msg({message: `View ${displayName}’s profile`}))}
            onPress={() =>
              navigation->ConvoUi.navigate(#Profile, {name: ProfileModeration.did(profile)})}
          >
            <ConvoUi.ItemIcon icon={SvgIconPerson.\"Person_Stroke2_Corner2_Rounded"} />
            <ConvoUi.ItemText>
              {Lingui.trans(Lingui.msg({message: "Go to profile"}))}
            </ConvoUi.ItemText>
          </ConvoUi.Item>
          {canMessageMember
            ? <ConvoUi.Item
                label={l(Lingui.msg({message: `Message ${displayName}`}))}
                onPress=handleMessageMember
              >
                <ConvoUi.ItemIcon icon={SvgIconMessage.\"Message_Stroke2_Corner0_Rounded"} />
                <ConvoUi.ItemText>
                  {Lingui.trans(Lingui.msg({message: "Message", context: "action"}))}
                </ConvoUi.ItemText>
              </ConvoUi.Item>
            : React.null}
        </ConvoUi.Group>
        <ConvoUi.Divider />
        <ConvoUi.Group>
          <ConvoUi.Item
            destructive=true
            label={isBlocking(profile)
              ? l(Lingui.msg({message: `Unblock ${displayName}`}))
              : l(Lingui.msg({message: `Block ${displayName}`}))}
            onPress={isBlocking(profile)
              ? () => handleBlockMember()->ignore
              : ConvoUi.openControl(blockMemberPrompt)}
          >
            <ConvoUi.ItemIcon
              icon={isBlocking(profile)
                ? SvgIconPerson.\"PersonCheck_Stroke2_Corner0_Rounded"
                : SvgIconPerson.\"PersonX_Stroke2_Corner0_Rounded"}
            />
            <ConvoUi.ItemText>
              {React.string(
                isBlocking(profile)
                  ? l(Lingui.msg({message: "Unblock"}))
                  : l(Lingui.msg({message: "Block"})),
              )}
            </ConvoUi.ItemText>
          </ConvoUi.Item>
          {isOwner
            ? <ConvoUi.Item
                destructive=true
                label={l(Lingui.msg({message: `Remove ${displayName} from this group chat`}))}
                onPress={ConvoUi.openControl(removeMemberPrompt)}
              >
                <ConvoUi.ItemIcon
                  icon={SvgIconArrowBoxLeft.\"ArrowBoxLeft_Stroke2_Corner0_Rounded"}
                />
                <ConvoUi.ItemText>
                  {Lingui.trans(Lingui.msg({message: "Remove from chat"}))}
                </ConvoUi.ItemText>
              </ConvoUi.Item>
            : React.null}
        </ConvoUi.Group>
      </ConvoUi.Outer>
    </ConvoUi.Root>
    <BlockDialog
      control=blockMemberPrompt profile onBlock=handleBlockMember currentConvoId=convoId
    />
    <RemovePrompt
      control=removeMemberPrompt
      displayName
      onConfirm={() => removeMembers({members: [ProfileModeration.did(profile)]})}
    />
  </>
}

let make = \"MemberMenu"
