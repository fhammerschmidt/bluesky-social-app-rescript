module Style = NativeStyle

type params = {conversation: string}
type props = {route: ReactNavigation.route<params>}
type logDetails = {message: JsPromise.reason}

@module("#/logger") @scope("logger")
external logError: (string, logDetails) => unit = "error"

let errorToast = message => DmMessageActionUi.toastWithOptions(message, {kind: #error})
let successToast = DmMessageActionUi.toast

type color = [#secondary | #negative_subtle]

module Button = {
  type props = {
    color: color,
    disabled?: bool,
    size: [#large],
    shape: [#round],
    label: string,
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module SettingsButton = {
  type props = {
    color?: color,
    disabled?: bool,
    icon: TEMPLATE.icon,
    label: string,
    text: string,
    onPress: unit => unit,
  }

  @react.componentWithProps
  let make = ({?color, ?disabled, icon, label, text, onPress}: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView style={Style.Array([RescriptUi.alignCenter])}>
      <Button
        color={color->Option.getOr(#secondary)}
        ?disabled
        size=#large
        shape=#round
        label
        onPress
        style={Style.Array([
          Style.Object(dict{"width": JsValue.toUnknown(48.0), "height": JsValue.toUnknown(48.0)}),
        ])}
      >
        <ConvoUi.ButtonIcon icon size=#md />
      </Button>
      <RescriptUi.Text
        numberOfLines=1.0
        maxFontSizeMultiplier=2.5
        style={Style.Array([
          RescriptUi.textXs,
          RescriptUi.fontMedium,
          RescriptUi.textCenter,
          RescriptUi.ptXs,
          Style.Object(theme.atoms.text),
        ])}
      >
        {React.string(text)}
      </RescriptUi.Text>
    </NativeView>
  }
}

type lockPhase = Unlocked | Locked | PermanentlyLocked | OtherLockStatus

let lockPhase = status =>
  switch status {
  | "unlocked" => Unlocked
  | "locked" => Locked
  | "locked-permanently" => PermanentlyLocked
  | _ => OtherLockStatus
  }

let navigateBackToMessages = navigation =>
  ReactNavigation.dispatch(
    navigation,
    NavigationActions.getMessagesNavigationAction(
      Some({animation: #pop}),
      Some(ReactNavigation.getState(navigation)),
      Some(#replace),
    ),
  )

module SettingsHeader = {
  type props = {
    convo: Util.convoWithDetails,
    isOwner: bool,
    moderationOpts: ProfileModeration.options,
  }

  @react.componentWithProps
  let make = ({convo, isOwner, moderationOpts}: props) => {
    let theme = RescriptUi.useTheme()
    let {i18n, translate} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let navigation = ReactNavigation.useNavigation()
    let convoId = convo.view.id
    let details = ConvoDetailsPolicy.groupDetails(convo)
    let groupName = details.name
    let (newGroupName, setNewGroupName) = ReactState.useStringState(groupName)
    let lockStatus = lockPhase(details.lockStatus)
    let isJoinLinkEnabled =
      isOwner || details.joinLink->Option.mapOr(false, link => link.enabledStatus === "enabled")
    let reportSubjectDid = convo.primaryMember->Option.map(ProfileModeration.did)
    let muted = ConvoProvider.muted(convo.view)

    let logViewOnce = Once.useCallOnce(None)
    React.useEffect4(() => {
      logViewOnce(
        Some(
          () =>
            ax->PostUi.metric(
              "groupchat:settings:view",
              dict{"convoId": JsValue.toUnknown(convoId), "isOwner": JsValue.toUnknown(isOwner)},
            ),
        ),
      )
      None
    }, (ax, convoId, isOwner, logViewOnce))

    let {mutate: editGroupName, isPending: isEditingName} = EditGroupChatName.useEditGroupChatName(
      Some(convoId),
      {
        onSuccess: _ => {
          ax->PostUi.metric("groupchat:owner:editName", dict{"convoId": JsValue.toUnknown(convoId)})
          successToast(
            translate(Lingui.msg({message: "Group chat name updated", context: "toast"})),
          )
        },
        onError: error => {
          setNewGroupName(groupName)
          logError("Failed to edit group chat name", {message: error})
          errorToast(translate(Lingui.msgTag`Failed to edit group chat name`))
        },
      },
    )
    let {mutate: muteConvo, isPending: isMuting} = MuteConversation.useMuteConvo(
      Some(convoId),
      {
        onSuccess: data =>
          if ConvoProvider.muted(data.convo) {
            ax->PostUi.metric("groupchat:mute", dict{"convoId": JsValue.toUnknown(convoId)})
            successToast(translate(Lingui.msg({message: "Group chat muted", context: "toast"})))
          } else {
            ax->PostUi.metric("groupchat:unmute", dict{"convoId": JsValue.toUnknown(convoId)})
            successToast(translate(Lingui.msg({message: "Group chat unmuted", context: "toast"})))
          },
        onError: error => {
          logError("Failed to mute group chat", {message: error})
          errorToast(translate(Lingui.msgTag`Failed to mute group chat`))
        },
      },
    )
    let {mutate: leaveConvo, isPending: isLeaving} = LeaveConversation.useLeaveConvo(
      Some(convoId),
      {
        onSuccess: _ => {
          ax->PostUi.metric(
            "groupchat:leave",
            dict{"convoId": JsValue.toUnknown(convoId), "isOwner": JsValue.toUnknown(isOwner)},
          )
          navigateBackToMessages(navigation)
        },
        onError: error => {
          logError("Failed to leave group chat", {message: error})
          errorToast(
            translate(Lingui.msg({message: "Failed to leave group chat", context: "toast"})),
          )
        },
      },
    )
    let {
      mutate: lockConvo,
      mutateAsync: lockConvoAsync,
      isPending: isLocking,
    } = LockConversation.useLockConvo(
      Some(convoId),
      {
        onSuccess: (data, {?silent}) =>
          switch LexiconBindings.asType(LockConversation.groupSchema, data.convo.kind) {
          | Nullable.Value(group) if silent !== Some(true) =>
            if group.lockStatus === "locked" {
              ax->PostUi.metric("groupchat:owner:lock", dict{"convoId": JsValue.toUnknown(convoId)})
              successToast(translate(Lingui.msg({message: "Group chat locked", context: "toast"})))
            } else {
              ax->PostUi.metric(
                "groupchat:owner:unlock",
                dict{"convoId": JsValue.toUnknown(convoId)},
              )
              successToast(
                translate(Lingui.msg({message: "Group chat unlocked", context: "toast"})),
              )
            }
          | _ => ()
          },
        onError: (error, {lock}) =>
          if lock {
            logError("Failed to lock group chat", {message: error})
            errorToast(translate(Lingui.msgTag`Failed to lock group chat`))
          } else if (
            DmStatusUi.matchError(error->JsValue.toUnknown, DmStatusUi.unlockConvoMethod) ===
              Some(#ConvoLockedByModeration)
          ) {
            errorToast(translate(Lingui.msgTag`This chat is locked by a moderation action`))
          } else {
            logError("Failed to unlock group chat", {message: error})
            errorToast(translate(Lingui.msgTag`Failed to unlock group chat`))
          },
      },
    )
    let leaveAndLockConvo = async () => {
      let canLeave = if lockStatus === Unlocked {
        await NativeControl.createPreparedAwaitRecovery(
          () => (),
          _ => None,
          (_, _) => (),
          () => lockConvoAsync({lock: true, silent: true}),
          (_, _) => true,
          (_, _) => false,
        )()
      } else {
        true
      }
      if canLeave {
        leaveConvo()
      }
    }

    let inviteLinkDialog = BadgeUi.useDialogControl()
    let editNamePrompt = DmReactionUi.usePromptControl()
    let lockChatPrompt = DmReactionUi.usePromptControl()
    let leaveChatPrompt = DmReactionUi.usePromptControl()
    let leaveAndLockChatPrompt = DmReactionUi.usePromptControl()
    let reportControl = DmReactionUi.usePromptControl()
    let deleteControl = DmReactionUi.usePromptControl()
    let openEditNamePrompt = () => {
      setNewGroupName(groupName)
      ConvoUi.openControl(editNamePrompt)()
    }
    let createdAt = Date.fromString(details.createdAt)
    let canLockGroupChat =
      isOwner && lockStatus !== PermanentlyLocked && !details.lockStatusModerationOverride
    let groupNameComponent =
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.text2xl,
          RescriptUi.fontBold,
          RescriptUi.textCenter,
          RescriptUi.ptLg,
          Style.Object(theme.atoms.text),
        ])}
      >
        {React.string(groupName)}
      </RescriptUi.Text>

    <>
      <NativeView
        style={Style.Array([
          RescriptUi.pxXl,
          RescriptUi.py4xl,
          RescriptUi.borderB,
          Style.Object(theme.atoms.border_contrast_low),
        ])}
      >
        <NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.justifyCenter])}>
          <AvatarBubbles profiles={convo.members} />
        </NativeView>
        {isOwner
          ? <NativePressable.HintHitSlopAction
              accessibilityRole=#button
              accessibilityHint={translate(Lingui.msgTag`Edit this group chat’s name`)}
              hitSlop=RescriptUi.hitSlop10
              onPress=openEditNamePrompt
            >
              {groupNameComponent}
            </NativePressable.HintHitSlopAction>
          : groupNameComponent}
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.textCenter,
            RescriptUi.ptXs,
            RescriptUi.pxXl,
            Style.Object(theme.atoms.text_contrast_high),
          ])}
        >
          {Lingui.trans(
            Lingui.msgTag`Created ${Lingui.Text(
              i18n->Lingui.dateWithParts(
                createdAt,
                {month: #long, day: #numeric, year: Some(#numeric)},
              ),
            )}`,
          )}
        </RescriptUi.Text>
        <NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            RescriptUi.gap2xl,
            RescriptUi.pt2xl,
            RescriptUi.flexWrap,
          ])}
        >
          <SettingsButton
            color={muted ? #negative_subtle : #secondary}
            disabled={isMuting || lockStatus !== Unlocked}
            icon={muted
              ? SvgIconBell2.\"Bell2Off_Stroke2_Corner0_Rounded"
              : SvgIconBell2.\"Bell2_Stroke2_Corner0_Rounded"}
            label={muted
              ? translate(Lingui.msgTag`Unmute this group chat`)
              : translate(Lingui.msgTag`Mute this group chat`)}
            text={muted ? translate(Lingui.msgTag`Muted`) : translate(Lingui.msgTag`Mute`)}
            onPress={() => muteConvo({mute: !muted})}
          />
          {isOwner
            ? <SettingsButton
                disabled={isEditingName || lockStatus !== Unlocked}
                icon={SvgIconEditBig.\"EditBig_Stroke2_Corner0_Rounded"}
                label={translate(Lingui.msgTag`Edit this group chat’s name`)}
                text={translate(Lingui.msgTag`Edit name`)}
                onPress=openEditNamePrompt
              />
            : React.null}
          {isJoinLinkEnabled
            ? <SettingsButton
                disabled={lockStatus !== Unlocked}
                icon={SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded"}
                label={isOwner
                  ? translate(Lingui.msgTag`Create or modify an invite link for this group chat`)
                  : translate(Lingui.msgTag`View the invite link for this group chat`)}
                text={translate(Lingui.msgTag`Invite link`)}
                onPress={ConvoUi.openControl(inviteLinkDialog)}
              />
            : React.null}
          {canLockGroupChat
            ? <SettingsButton
                color={lockStatus === Locked ? #negative_subtle : #secondary}
                disabled=isLocking
                icon={SvgIconLock.\"Lock_Stroke2_Corner0_Rounded"}
                label={lockStatus === Locked
                  ? translate(Lingui.msgTag`Unlock this group chat`)
                  : translate(Lingui.msgTag`Lock this group chat`)}
                text={lockStatus === Locked
                  ? translate(Lingui.msgTag`Locked`)
                  : translate(Lingui.msgTag`Lock`)}
                onPress={lockStatus === Locked
                  ? () => lockConvo({lock: false})
                  : ConvoUi.openControl(lockChatPrompt)}
              />
            : React.null}
          {!isOwner && reportSubjectDid->Option.isSome
            ? <SettingsButton
                icon={SvgIconFlag.\"Flag_Stroke2_Corner0_Rounded"}
                label={translate(Lingui.msgTag`Report this group chat`)}
                text={translate(Lingui.msgTag`Report`)}
                onPress={ConvoUi.openControl(reportControl)}
              />
            : React.null}
          <SettingsButton
            disabled={isLeaving || (isOwner && isLocking)}
            icon={SvgIconArrowBoxLeft.\"ArrowBoxLeft_Stroke2_Corner0_Rounded"}
            label={translate(Lingui.msgTag`Leave this group chat`)}
            text={translate(Lingui.msgTag`Leave`)}
            onPress={isOwner
              ? ConvoUi.openControl(leaveAndLockChatPrompt)
              : ConvoUi.openControl(leaveChatPrompt)}
          />
        </NativeView>
      </NativeView>
      <Prompts.EditNameView
        control=editNamePrompt
        value=newGroupName
        onChangeText=setNewGroupName
        onConfirm={() => editGroupName({name: newGroupName})}
      />
      {switch convo.primaryMember {
      | Some(owner) =>
        <InviteLinkDialog convo owner control=inviteLinkDialog isOwner moderationOpts />
      | _ => React.null
      }}
      <Prompts.LockChatView control=lockChatPrompt onConfirm={() => lockConvo({lock: true})} />
      <Prompts.LeaveChatView control=leaveChatPrompt groupName onConfirm=leaveConvo />
      <Prompts.LeaveAndLockChatView
        control=leaveAndLockChatPrompt groupName onConfirm={() => leaveAndLockConvo()->ignore}
      />
      {switch reportSubjectDid {
      | Some(did) =>
        <>
          <ReportConversationDialog
            control=reportControl
            convoId
            did
            onAfterSubmit={_ => DialogTypes.openControl(deleteControl)}
          />
          <AfterReportConversationDialog
            control=deleteControl currentScreen=#conversation params={{convoId, did}}
          />
        </>
      | _ => React.null
      }}
    </>
  }
}

@tag("type")
type item =
  | @as("MEMBERS_AND_REQUESTS") MembersAndRequests({key: string})
  | @as("ADD_MEMBERS_LINK") AddMembersLink({key: string})
  | @as("CHAT_MEMBER")
  ChatMember({key: string, profile: ProfileModeration.view, status: MemberMenu.role})
  | @as("CHAT_MEMBER_PLACEHOLDER") ChatMemberPlaceholder({key: string})

let keyExtractor = item =>
  switch item {
  | MembersAndRequests({key})
  | AddMembersLink({key})
  | ChatMember({key})
  | ChatMemberPlaceholder({key}) => key
  }

@get external memberKind: ProfileModeration.view => unknown = "kind"

let isGroupMember = member => {
  let kind = memberKind(member)
  typeof(kind) === #undefined || LexiconBindings.isType(DmLexicon.groupConvoMember, kind)
}

type listProps = {
  data: array<item>,
  contentContainerStyle: Style.t,
  desktopFixedHeight: bool,
  initialNumToRender: int,
  keyExtractor: item => string,
  @as("ListHeaderComponent") listHeaderComponent: React.element,
  renderItem: NativeControls.FlatList.item<item> => React.element,
  sideBorders: bool,
  windowSize: int,
  refreshing: bool,
  onRefresh: unit => unit,
}

module List = {
  @module("#/view/com/util/List") external make: React.component<listProps> = "List"
}

module GroupSettings = {
  type props = {convo: Util.convoWithDetails, moderationOpts: ProfileModeration.options}

  @react.componentWithProps
  let make = ({convo, moderationOpts}: props) => {
    let (isPTRing, setIsPTRing) = ReactState.useBoolState(false)
    let initialNumToRender = ChatListScreenUi.useInitialNumToRender({minItemHeight: 68.0})
    let bottomBarOffset = ConversationScreenUi.useBottomBarOffset()
    let currentDid =
      ListQueryContext.useSession().currentAccount
      ->Nullable.toOption
      ->Option.map(account => account.did)
    let ownerDid = convo.primaryMember->Option.map(ProfileModeration.did)
    let isOwner = ownerDid->Option.isSome && ownerDid === currentDid
    let details = ConvoDetailsPolicy.groupDetails(convo)
    let membersQuery = ListConvoMembers.useListConvoMembersQuery({
      convoId: convo.view.id,
      placeholderData: convo.members,
    })
    let memberListData = membersQuery.data->Nullable.toOption->Option.getOr([])
    let joinRequests = ListJoinRequests.useListJoinRequestsQuery({
      convoId: Some(convo.view.id),
      enabled: isOwner,
    })
    let requestCount =
      joinRequests.data
      ->Nullable.toOption
      ->Option.mapOr(0.0, data =>
        data.pages->Array.reduce(0.0, (sum, page) => sum + Int.toFloat(page.requests->Array.length))
      )
    let groupMembers = memberListData->Array.filter(isGroupMember)
    groupMembers
    ->Array.sort((a, b) => {
      let aIsOwner = Some(ProfileModeration.did(a)) === ownerDid
      let bIsOwner = Some(ProfileModeration.did(b)) === ownerDid
      let aIsSelf = Some(ProfileModeration.did(a)) === currentDid
      let bIsSelf = Some(ProfileModeration.did(b)) === currentDid
      if aIsOwner !== bIsOwner {
        aIsOwner ? -1.0 : 1.0
      } else if aIsSelf !== bIsSelf {
        aIsSelf ? -1.0 : 1.0
      } else if isOwner {
        let aBlocked = BlockedAndMuted.isBlockedOrBlocking(a)
        let bBlocked = BlockedAndMuted.isBlockedOrBlocking(b)
        aBlocked !== bBlocked ? (aBlocked ? -1.0 : 1.0) : 0.0
      } else {
        0.0
      }
    })
    ->ignore

    let items = [MembersAndRequests({key: "members-and-requests"})]
    if isOwner && details.lockStatus === "unlocked" {
      items->Array.push(AddMembersLink({key: "add-members-link"}))->ignore
    }
    for profile of groupMembers {
      let did = ProfileModeration.did(profile)
      items
      ->Array.push(
        ChatMember({key: did, profile, status: ownerDid === Some(did) ? #owner : #standard}),
      )
      ->ignore
    }
    let placeholderCount = Math.max(
      0.0,
      details.memberCount - Int.toFloat(groupMembers->Array.length),
    )
    for i in 0 to Int.fromFloat(Math.ceil(placeholderCount)) - 1 {
      items
      ->Array.push(ChatMemberPlaceholder({key: `chat-member-placeholder-${Int.toString(i)}`}))
      ->ignore
    }
    let renderItem = ({item}: NativeControls.FlatList.item<item>) =>
      switch item {
      | MembersAndRequests(_) =>
        <MembersAndRequests convo requestCount hasMoreRequests={joinRequests.hasNextPage} isOwner />
      | AddMembersLink(_) => <AddMembersLink convo />
      | ChatMember({profile, status}) => <Member convo profile status isOwner />
      | ChatMemberPlaceholder(_) => <Member.Placeholder />
      }
    let onRefresh = () => {
      setIsPTRing(true)
      NativeControl.createAwaitGuard(
        () => membersQuery.refetch(),
        () => setIsPTRing(false),
        error => {
          logError("Failed to refresh group chat members", {message: error})
          setIsPTRing(false)
        },
      )()->ignore
    }
    <List
      data=items
      contentContainerStyle={Style.Object(
        dict{
          "paddingBottom": JsValue.toUnknown(
            bottomBarOffset + RescriptUi.paddingBottom(RescriptUi.pbXl),
          ),
        },
      )}
      desktopFixedHeight=true
      initialNumToRender
      keyExtractor
      listHeaderComponent={<SettingsHeader convo isOwner moderationOpts />}
      renderItem
      sideBorders=false
      windowSize=11
      refreshing=isPTRing
      onRefresh
    />
  }
}

type screenState =
  Awaiting | Failed | WrongKind | Ready(Util.convoWithDetails, ProfileModeration.options)

module SettingsInner = {
  type props = {convoId: string}

  @react.componentWithProps
  let make = ({convoId}: props) => {
    let {translate} = Lingui.useLingui()
    let navigation = ReactNavigation.useNavigation()
    let moderationOpts = ConvoHeaderUi.useModerationOpts()->Nullable.toOption
    let currentDid =
      ListQueryContext.useSession().currentAccount
      ->Nullable.toOption
      ->Option.map(account => account.did)
    let query = ConversationQueries.useConvoQuery({convoId: convoId})
    let convo =
      ReactQuery.fullData(query)->Option.flatMap(data =>
        Util.parseConvoView(data, currentDid)->Null.toOption
      )
    let state = if JsValue.isTruthy(ReactQuery.fullErrorObserved(query)) {
      Failed
    } else {
      switch (convo, moderationOpts) {
      | (Some(convo), Some(moderationOpts)) =>
        convo.kind === #group ? Ready(convo, moderationOpts) : WrongKind
      | _ => Awaiting
      }
    }
    switch state {
    | Failed =>
      <ConversationScreenUi.ErrorView
        title={translate(Lingui.msgTag`Something went wrong`)}
        message={translate(Lingui.msgTag`We couldn’t load this conversation’s settings`)}
        onRetry={() => ReactQuery.fullRefetchObserved(query)()->ignore}
      />
    | Awaiting =>
      <NativeView
        style={Style.Array([RescriptUi.flex1, RescriptUi.alignCenter, RescriptUi.justifyCenter])}
      >
        <ConversationScreenUi.Loader size=#xl />
      </NativeView>
    | WrongKind =>
      <ConversationScreenUi.ErrorView
        title={translate(Lingui.msgTag`Wrong kind of conversation`)}
        message={translate(Lingui.msgTag`This screen is only available for group conversations.`)}
        onGoBack={() => ConversationScreenUi.goBack(navigation, #replace)}
      />
    | Ready(convo, moderationOpts) => <GroupSettings convo moderationOpts />
    }
  }
}

@react.componentWithProps
let make = ({route}: props) => {
  let navigation = ReactNavigation.useNavigation()
  let convoId = route.params.conversation
  <LayoutHeaderUi.Screen>
    <LayoutHeaderUi.Outer>
      <LayoutHeaderUi.BackButton
        onPress={event => {
          if AppEnv.isWeb && !ReactNavigation.canGoBack(navigation) {
            BadgeUi.preventDefault(event)
            ReactNavigation.navigateWithParams(
              navigation,
              "MessagesConversation",
              {conversation: convoId},
            )
          }
        }}
      />
      <LayoutHeaderUi.Content>
        <LayoutHeaderUi.TitleText>
          {Lingui.trans(Lingui.msgTag`Group chat settings`)}
        </LayoutHeaderUi.TitleText>
      </LayoutHeaderUi.Content>
      <LayoutHeaderUi.Slot />
    </LayoutHeaderUi.Outer>
    <SettingsInner convoId />
  </LayoutHeaderUi.Screen>
}

let \"MessagesConversationSettingsScreen" = make
