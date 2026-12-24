module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui

type props = {
  profile: Profile.view,
  moderation: Profile.decision,
  moderationOpts: Profile.options,
  onFollow?: unit => unit,
  onUnfollow?: unit => unit,
  minimal?: bool,
}

type toggle = (
  unit => promise<unknown>,
  string,
  Profile.decision,
  option<unit => unit>,
  Lingui.descriptor => string,
) => promise<unit>

type actions = {
  follow: toggle,
  unfollow: toggle,
  unblock: (unit => promise<unknown>, Lingui.descriptor => string) => promise<unit>,
}

let following = profile =>
  switch profile->Profile.viewer {
  | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer.following)
  | _ => false
  }

let followedBy = profile =>
  switch profile->Profile.viewer {
  | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer->Profile.followedBy)
  | _ => false
  }

let subscriptionsAllowed = profile => {
  let allowSubscriptions = switch profile->Profile.associated {
  | Some(associated) =>
    switch associated->Profile.associatedActivitySubscription {
    | Nullable.Value(subscription) => subscription->Profile.allowSubscriptions
    | _ => Nullable.undefined
    }
  | None => Nullable.undefined
  }
  switch allowSubscriptions {
  | Nullable.Value("followers") | Undefined => following(profile)
  | Value("mutuals") => following(profile) && followedBy(profile)
  | _ => false
  }
}

let displayNameOrHandle = profile =>
  switch profile->Profile.displayName {
  | Some(name) if Bindings.JsValue.isTruthy(name) => name
  | _ => profile->Profile.handle
  }

let useHeaderStandardButtonsCore = (
  {profile, moderation, moderationOpts, ?onFollow, ?onUnfollow, ?minimal}: props,
  actions: actions,
) => {
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let {hasSession, ?currentAccount} = ProfileHeaderActionsUi.useSession()
  let haptics = ProfileHeaderActionsUi.useHaptics()
  let requireAuth = ProfileHeaderActionsUi.useRequireAuth()
  let (queueFollow, queueUnfollow) = ProfileHeaderActionsUi.useProfileFollowMutationQueue(
    profile,
    #ProfileHeader,
  )
  let (_, queueUnblock) = ProfileHeaderActionsUi.useProfileBlockMutationQueue(profile)
  let editProfileControl = BadgeUi.useDialogControl()
  let inviteFriendsControl = BadgeUi.useDialogControl()
  let unblockPromptControl = DraftUi.usePromptControl()
  let isMe =
    currentAccount->Nullable.fromOption->Nullable.toOption->Option.map(account => account.did) ===
      Some(profile->Profile.did)

  let onPressFollow = () => {
    haptics.confirm()
    let name = displayNameOrHandle(profile)
    requireAuth(() => actions.follow(queueFollow, name, moderation, onFollow, l))
  }

  let onPressUnfollow = () => {
    haptics.confirm()
    let name = displayNameOrHandle(profile)
    requireAuth(() => actions.unfollow(queueUnfollow, name, moderation, onUnfollow, l))
  }

  let subscriptionsAllowed = React.useMemo1(() => subscriptionsAllowed(profile), [profile])
  let minimalEnabled = Bindings.JsValue.isTruthy(minimal)

  <>
    {if isMe {
      <>
        <BadgeUi.SmallActionButton
          testID="profileHeaderEditProfileButton"
          size=#small
          color=#secondary
          onPress={() => {
            haptics.tap()
            editProfileControl->BadgeUi.openDialog
          }}
          label={l(Lingui.msgTag`Edit profile`)}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Edit Profile`)}</BadgeUi.ButtonText>
        </BadgeUi.SmallActionButton>
        {ProfileHeaderActionsUi.isNative
          ? <BadgeUi.SmallActionButton
              testID="profileHeaderShareButton"
              size=#small
              color=#secondary
              shape=#round
              hitSlop={{top: 6., bottom: 6., left: 2., right: 2.}}
              onPress={() => {
                haptics.tap()
                ax->PostUi.metric(
                  "invite:dialog:open",
                  dict{"logContext": Bindings.JsValue.toUnknown("ProfileHeader")},
                )
                inviteFriendsControl->BadgeUi.openDialog
              }}
              label={l(Lingui.msgTag`Invite friends`)}
            >
              <BadgeUi.SizedButtonIcon
                icon={SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"}
              />
            </BadgeUi.SmallActionButton>
          : Bindings.ReactElements.falseNode}
        <ProfileHeaderActionsUi.EditProfileDialog profile control=editProfileControl />
        {ProfileHeaderActionsUi.isNative
          ? <InviteFriendsDialog control=inviteFriendsControl />
          : Bindings.ReactElements.falseNode}
      </>
    } else {
      let blocking = () =>
        switch profile->Profile.viewer {
        | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer->Profile.blocking)
        | _ => false
        }
      let blockingByList = () =>
        switch profile->Profile.viewer {
        | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer->Profile.blockingByList)
        | _ => false
        }
      let blockedBy = () =>
        switch profile->Profile.viewer {
        | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer->Profile.blockedBy)
        | _ => false
        }
      if blocking() {
        if blockingByList() {
          React.null
        } else {
          <BadgeUi.SmallActionButton
            testID="unblockBtn"
            size=#small
            color=#secondary
            label={l(Lingui.msgTag`Unblock`)}
            disabled={!hasSession}
            onPress={() => unblockPromptControl->BadgeUi.openDialog}
          >
            <BadgeUi.ButtonText>
              {Lingui.trans(Lingui.msg({message: "Unblock", context: "action"}))}
            </BadgeUi.ButtonText>
          </BadgeUi.SmallActionButton>
        }
      } else if !blockedBy() {
        <>
          {hasSession && (!minimalEnabled || following(profile))
            ? <>
                {subscriptionsAllowed
                  ? <ProfileHeaderActionsUi.SubscribeProfileButton
                      profile moderationOpts disableHint=minimal
                    />
                  : Bindings.ReactElements.falseNode}
                <MessageProfileButton profile />
              </>
            : Bindings.ReactElements.falseNode}
          {!minimalEnabled || !following(profile)
            ? <BadgeUi.SmallActionButton
                testID={following(profile) ? "unfollowBtn" : "followBtn"}
                size=#small
                color={following(profile) ? #secondary : #primary}
                label={following(profile)
                  ? l(Lingui.msgTag`Unfollow ${Lingui.Text(profile->Profile.handle)}`)
                  : l(Lingui.msgTag`Follow ${Lingui.Text(profile->Profile.handle)}`)}
                onPress={following(profile) ? onPressUnfollow : onPressFollow}
              >
                {!following(profile)
                  ? <BadgeUi.SizedButtonIcon
                      icon={SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"}
                    />
                  : Bindings.ReactElements.falseNode}
                <BadgeUi.ButtonText>
                  {following(profile)
                    ? Lingui.trans(Lingui.msgTag`Following`)
                    : followedBy(profile)
                    ? Lingui.trans(Lingui.msgTag`Follow back`)
                    : Lingui.trans(Lingui.msgTag`Follow`)}
                </BadgeUi.ButtonText>
              </BadgeUi.SmallActionButton>
            : Bindings.ReactElements.falseNode}
        </>
      } else {
        React.null
      }
    }}
    <ProfileHeaderActionsUi.ProfileMenu profile />
    <DraftUi.Prompt.Basic
      control=unblockPromptControl
      title={l(Lingui.msgTag`Unblock Account?`)}
      description={l(
        Lingui.msgTag`The account will be able to interact with you after unblocking.`,
      )}
      onConfirm={() => actions.unblock(queueUnblock, l)->ignore}
      confirmButtonCta={l(Lingui.msgTag`Unblock`)}
      confirmButtonColor=#negative
    />
  </>
}
