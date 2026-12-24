module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle

// Keep the description in sync with MAX_LABELERS in #/lib/constants.
module CantSubscribePrompt = {
  type props = {control: BadgeUi.dialogControl}

  let make = React.component(({control}: props) => {
    let l = Lingui.useLingui().translate
    <DraftUi.Prompt.Outer control>
      <DraftUi.Prompt.Content>
        <DraftUi.Prompt.Title>{React.string("Unable to subscribe")}</DraftUi.Prompt.Title>
        <DraftUi.Prompt.Description>
          {Lingui.trans(
            Lingui.msgTag`We're sorry! You can only subscribe to twenty labelers, and you've reached your limit of twenty.`,
          )}
        </DraftUi.Prompt.Description>
      </DraftUi.Prompt.Content>
      <DraftUi.Prompt.Actions>
        <DraftUi.Prompt.Action onPress={() => control->BadgeUi.close} cta={l(Lingui.msgTag`OK`)} />
      </DraftUi.Prompt.Actions>
    </DraftUi.Prompt.Outer>
  })
}

type props = {profile: Profile.view, minimal?: bool}

let isSubscribed = (
  profile,
  variables: Nullable.t<ProfileHeaderLabelerUi.subscriptionVariables>,
  preferences: Nullable.t<ProfileHeaderLabelerUi.preferenceData>,
) => {
  let subscribe = switch variables {
  | Nullable.Value(variables) => variables.subscribe
  | _ => Nullable.undefined
  }
  switch subscribe {
  | Nullable.Value(subscribe) => subscribe
  | _ =>
    switch preferences {
    | Nullable.Value(preferences) =>
      preferences.moderationPrefs.labelers
      ->Array.find(l => l.did === profile->Profile.did)
      ->Option.isSome
    | _ => false
    }
  }
}

let canMessage = profile =>
  switch profile->Profile.viewer {
  | Nullable.Value(viewer) =>
    !Bindings.JsValue.isTruthy(viewer->Profile.blockedBy) &&
    !Bindings.JsValue.isTruthy(viewer->Profile.blocking)
  | _ => true
  }

let useLabelerButtonsCore = (
  {profile, ?minimal}: props,
  subscribe: ProfileHeaderLabelerUi.toggleSubscription,
) => {
  let t = RescriptUi.useTheme()
  let ax = PostUi.useAnalytics()
  let l = Lingui.useLingui().translate
  let {?currentAccount, hasSession} = ProfileHeaderActionsUi.useSession()
  let requireAuth = ProfileHeaderActionsUi.useRequireAuth()
  let haptics = ProfileHeaderActionsUi.useHaptics()
  let editProfileControl = BadgeUi.useDialogControl()
  let inviteFriendsControl = BadgeUi.useDialogControl()
  let {data: preferences} = ProfileHeaderLabelerUi.usePreferencesQuery()
  let {
    mutateAsync: toggleSubscription,
    variables,
    reset,
  } = ProfileHeaderLabelerUi.useLabelerSubscriptionMutation()
  let isSubscribed = isSubscribed(profile, variables, preferences)
  let cantSubscribePrompt = DraftUi.usePromptControl()
  let isMe =
    currentAccount->Nullable.fromOption->Nullable.toOption->Option.map(account => account.did) ===
      Some(profile->Profile.did)
  let onPressSubscribe = () =>
    requireAuth(() =>
      subscribe(profile, isSubscribed, haptics, toggleSubscription, ax, reset, cantSubscribePrompt)
    )

  <>
    {hasSession && !isMe && canMessage(profile)
      ? <MessageProfileButton profile />
      : Bindings.ReactElements.falseNode}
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
          style={RescriptUi.roundedFull}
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
                icon={SvgIconArrow.\"ArrowShareRight_Stroke2_Corner2_Rounded"}
              />
            </BadgeUi.SmallActionButton>
          : Bindings.ReactElements.falseNode}
        <ProfileHeaderActionsUi.EditProfileDialog profile control=editProfileControl />
        {ProfileHeaderActionsUi.isNative
          ? <InviteFriendsDialog control=inviteFriendsControl />
          : Bindings.ReactElements.falseNode}
      </>
    } else if (
      !Moderation.isAppLabeler(Moderation.Did(profile->Profile.did)) &&
      !Bindings.JsValue.isTruthy(minimal)
    ) {
      // Hidden in the minimal header: unlike profile follow state, subscription
      // state is not shadowed, so two buttons could otherwise go out of sync.
      <ProfileHeaderLabelerUi.SubscriptionButton
        testID="toggleSubscribeBtn"
        label={isSubscribed
          ? l(Lingui.msgTag`Unsubscribe from this labeler`)
          : l(Lingui.msgTag`Subscribe to this labeler`)}
        onPress=onPressSubscribe
      >
        {({hovered, pressed}) =>
          <Bindings.NativeView
            style={Style.Array([
              Style.Object(
                dict{
                  "paddingVertical": Bindings.JsValue.toUnknown(9),
                  "paddingHorizontal": Bindings.JsValue.toUnknown(12),
                  "borderRadius": Bindings.JsValue.toUnknown(6),
                  "gap": Bindings.JsValue.toUnknown(6),
                  "backgroundColor": Bindings.JsValue.toUnknown(
                    isSubscribed
                      ? (
                          hovered || pressed
                            ? t.palette.contrast_50
                            : t.palette->RescriptUi.contrast25
                        )
                      : hovered || pressed
                      ? RescriptUi.tempPurpleDark
                      : RescriptUi.tempPurple,
                  ),
                },
              ),
            ])}
          >
            <RescriptUi.Text
              style={Style.Array([
                Style.Object(
                  dict{
                    "color": Bindings.JsValue.toUnknown(
                      isSubscribed
                        ? t.palette->RescriptUi.contrast700
                        : t.palette->RescriptUi.white,
                    ),
                  },
                ),
                RescriptUi.fontSemiBold,
                RescriptUi.textCenter,
                RescriptUi.leadingTight,
              ])}
            >
              {isSubscribed
                ? Lingui.trans(Lingui.msgTag`Unsubscribe`)
                : Lingui.trans(Lingui.msgTag`Subscribe to Labeler`)}
            </RescriptUi.Text>
          </Bindings.NativeView>}
      </ProfileHeaderLabelerUi.SubscriptionButton>
    } else {
      React.null
    }}
    <ProfileHeaderActionsUi.ProfileMenu profile />
    <CantSubscribePrompt control=cantSubscribePrompt />
  </>
}
