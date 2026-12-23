module U = ChatListItemUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Dm = DmRequestListUi
let \"ChatListItemPortal" = U.portal
let \"JOIN_REQUESTS_THRESHOLD" = U.joinThreshold

module DirectChatItem = {
  let make = (props: U.chatProps) => {
    let {convo, moderationOpts, showMenu, selected, children} = props
    let l = Lingui.useLingui().translate
    let profile = U.useProfileShadow(convo.primaryMember->Option.getUnsafe)
    let {isWithinLeftPanel} = U.useSplitView()
    let moderation = React.useMemo2(
      () => Profile.moderate(profile, moderationOpts),
      (profile, moderationOpts),
    )
    let isDeletedAccount = DmInfoPanelUi.handle(profile) == "missing.invalid"
    let displayName = isDeletedAccount
      ? l(Lingui.msg({message: "Deleted Account"}))
      : CreateSanitizedDisplayName.createSanitizedDisplayName(
          profile,
          Some(true),
          Nullable.make(moderation->ConvoHeaderUi.displayNameModeration(#displayName)),
        )
    React.jsx(
      ChatListItemBase.make,
      {
        convo,
        avatar: <U.PreviewableUserAvatar
          profile size={isWithinLeftPanel ? 48. : 52.} moderation={moderation->Profile.ui("avatar")}
        />,
        primaryProfile: Some(profile),
        primaryProfileModeration: Some(moderation),
        title: displayName,
        subtitle: isDeletedAccount
          ? None
          : Some(Handles.sanitizeHandle(DmInfoPanelUi.handle(profile), Some("@"), None)),
        requestInfo: None,
        accessibilityHint: !isDeletedAccount
          ? l(Lingui.msgTag`Go to conversation with ${Lingui.Text(DmInfoPanelUi.handle(profile))}`)
          : l(
              Lingui.msg({
                message: "This conversation is with a deleted or a deactivated account. Press for options",
              }),
            ),
        showMenu,
        selected,
        isDeletedAccount,
        isBlockedAccount: moderation->U.blocked,
        showProfileBadges: true,
        postAlerts: Some(
          isWithinLeftPanel
            ? React.null
            : <U.PostAlerts
                modui={moderation->Profile.ui("contentList")}
                style={Style.Array([Dm.pb2xs, Ui.maxWFull, Ui.overflowHidden])}
              />,
        ),
        children,
      },
    )
  }

  let make = React.component(make)
}

module GroupChatItem = {
  let make = (props: U.chatProps) => {
    let {convo, moderationOpts, showMenu, selected, children} = props
    let l = Lingui.useLingui().translate
    let groupOwner = U.useMaybeProfileShadow(convo.primaryMember)
    let {isWithinLeftPanel} = U.useSplitView()
    let moderation = React.useMemo2(
      () => groupOwner->Option.map(owner => Profile.moderate(owner, moderationOpts)),
      (groupOwner, moderationOpts),
    )
    let details = convo->Util.groupDetails
    let chatName = details.name
    let count = details->U.unreadJoinRequestCount
    React.jsx(
      ChatListItemBase.make,
      {
        convo,
        avatar: React.jsx(
          AvatarBubbles.\"AvatarBubbles",
          {profiles: convo.members, size: isWithinLeftPanel ? 48. : 52.},
        ),
        title: chatName,
        accessibilityHint: l(Lingui.msgTag`Go to the group chat named "${Lingui.Text(chatName)}"`),
        primaryProfile: groupOwner,
        primaryProfileModeration: moderation,
        isBlockedAccount: false,
        isDeletedAccount: false,
        subtitle: None,
        requestInfo: switch count {
        | Some(count) if Bindings.JsValue.isTruthy(count) =>
          Some(
            count > \"JOIN_REQUESTS_THRESHOLD"
              ? l(
                  Lingui.msg({
                    message: Lingui.macroTemplate`${Lingui.Number(
                      \"JOIN_REQUESTS_THRESHOLD",
                    )}+ new join requests`,
                    context: "Displayed when there are more than 20 requests to join a group chat",
                  }),
                )
              : Lingui.pluralText(
                  convo->Util.groupDetails->U.unreadJoinRequestCount->Option.getUnsafe,
                  {one: "# new join request", other: "# new join requests"},
                ),
          )
        | _ => None
        },
        showProfileBadges: false,
        selected,
        showMenu,
        postAlerts: None,
        children,
      },
    )
  }

  let make = React.component(make)
}

let \"ChatListItem" = (props: U.props) => {
  let {convo: convoView, ?showMenu, ?selected, ?children} = props
  let showMenu = showMenu->Option.getOr(true)
  let selected = selected->Option.getOr(false)
  let {currentAccount} = DmInfoPanelUi.useSession()
  switch DmInfoPanelUi.useModerationOpts() {
  | Nullable.Value(moderationOpts) =>
    switch Util.parseConvoView(
      convoView,
      currentAccount->Nullable.toOption->Option.map(account => account.did),
    ) {
    | Null.Value(convo) =>
      let props = {U.convo, moderationOpts, showMenu, selected, children}
      switch convo.kind {
      | #direct => React.jsx(DirectChatItem.make, props)
      | #group => React.jsx(GroupChatItem.make, props)
      }
    | Null.Null => React.null
    }
  | _ => React.null
  }
}

let \"ChatListItem" = React.component(\"ChatListItem")
