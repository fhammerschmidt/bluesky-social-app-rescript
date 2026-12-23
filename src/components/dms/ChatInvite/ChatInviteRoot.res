module Invite = ChatInviteUi
module Context = ChatInviteContext
module Lex = LexiconBindings
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue

type props = {
  code: string,
  initialPreview?: Context.preview,
  currentConvoId?: string,
  hasFixedHeight: bool,
  children: React.element,
}

let \"Root" = (props: props) => {
  let {hasSession} = Invite.useSession()
  let l = Lingui.useLingui().translate
  let navigation = Invite.useNavigation()
  let {groupChatJoinDialogControl, setGroupChatJoinState} = Invite.useIntentDialogs()
  let initialData = switch props.initialPreview {
  | Some(preview) if JsValue.isTruthy(preview) => Some({Invite.joinLinkPreviews: [preview]})
  | _ => None
  }
  let {data, error, isPending} = Invite.useJoinLinkPreviewsQuery({
    codes: [props.code],
    hasSession,
    initialData,
  })
  let preview = data->Nullable.toOption->Option.flatMap(data => data.joinLinkPreviews->Array.get(0))
  let status = if isPending && !JsValue.isTruthy(preview) {
    #loading
  } else if JsValue.isTruthy(error) {
    #error
  } else if Lex.isType(Invite.previewSchema, preview) {
    #available
  } else {
    #unavailable
  }
  let action: option<Context.action> = switch Lex.asType(Invite.previewSchema, preview) {
  | Nullable.Value(preview) =>
    let convoId = preview.convo->Nullable.toOption->Option.map(convo => convo.id)
    let isFollowing =
      preview.owner
      ->Invite.ownerViewer
      ->Nullable.toOption
      ->Option.map(viewer => JsValue.isTruthy(viewer.followedBy))
      ->Option.getOr(false)
    let hasRequested =
      !JsValue.isTruthy(convoId) &&
      preview.viewer
      ->Nullable.toOption
      ->Option.map(viewer => viewer.requestedAt->Nullable.toOption->Option.isSome)
      ->Option.getOr(false)
    switch convoId {
    | Some(convoId) if JsValue.isTruthy(convoId) && Some(convoId) === props.currentConvoId =>
      Some({
        label: l(Lingui.msg({message: "Copy link"})),
        accessibilityHint: l(Lingui.msg({message: "Tap to copy this invite link"})),
        icon: SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded",
        side: #left,
        color: #primary,
        disabled: false,
        onPress: () => {
          Invite.copy(`https://bsky.app/chat/${preview.code}`)->ignore
          Invite.toast(l(Lingui.msg({message: "Copied to clipboard"})), {kind: #success})
        },
      })
    | Some(convoId) if JsValue.isTruthy(convoId) =>
      Some({
        label: l(Lingui.msg({message: "Open chat"})),
        accessibilityHint: l(Lingui.msg({message: "Tap to open this group chat"})),
        icon: SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded",
        side: #right,
        color: #primary,
        disabled: false,
        onPress: () => navigation->Invite.push(#MessagesConversation, {conversation: convoId}),
      })
    | _ =>
      let label = preview.requireApproval
        ? l(Lingui.msg({message: "Request to join"}))
        : l(Lingui.msg({message: "Join"}))
      let (canJoin, icon, label, color) = if preview.memberCount >= preview.memberLimit {
        (
          false,
          SvgIconRaisingHand.\"RaisingHand4Finger_Stroke2_Corner2_Rounded",
          l(Lingui.msg({message: "This chat is full"})),
          #secondary,
        )
      } else if preview.joinRule == "followedByOwner" && !isFollowing {
        (
          false,
          SvgIconRaisingHand.\"RaisingHand4Finger_Stroke2_Corner2_Rounded",
          l(Lingui.msg({message: "Only people the chat owner follows can join"})),
          #secondary,
        )
      } else if hasRequested {
        (
          true,
          SvgIconCheck.\"Check_Stroke2_Corner0_Rounded",
          l(Lingui.msg({message: "Requested"})),
          #secondary,
        )
      } else {
        (true, SvgIconArrowBoxRight.\"ArrowBoxRight_Stroke2_Corner3_Rounded", label, #primary)
      }
      Some({
        label,
        side: #left,
        accessibilityHint: preview.requireApproval
          ? l(Lingui.msg({message: "Tap to request access to join this group chat"}))
          : l(Lingui.msg({message: "Tap to join this group chat immediately"})),
        icon,
        color,
        disabled: !canJoin,
        onPress: () => {
          setGroupChatJoinState({code: preview.code})
          groupChatJoinDialogControl->BadgeUi.openDialog
        },
      })
    }
  | _ => None
  }
  React.jsx(
    Context.\"ChatInviteProvider",
    {
      value: Null.make({
        Context.code: props.code,
        status,
        preview,
        action,
        hasFixedHeight: props.hasFixedHeight,
      }),
      children: props.children,
    },
  )
}

let \"Root" = React.component(\"Root")
