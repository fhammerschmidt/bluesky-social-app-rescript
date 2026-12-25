module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration

let avatarKind = profile =>
  switch Profile.associated(profile) {
  | Some(associated) if Bindings.JsValue.isTruthy(associated.labeler) => #labeler
  | _ => #user
  }

module ProfilePreview = {
  type props = {profile: Profile.view}

  let make = React.component(({profile}: props) => {
    let t = RescriptUi.useTheme()
    let {gtMobile} = VerificationUi.useBreakpoints()
    let shadow = ProfileCardUi.useProfileShadow(profile)
    let moderationOpts = ListQueryContext.useModerationOpts()
    let live = LiveNowState.useActorStatus(Nullable.make(profile))->LiveStatusTypes.isActive
    switch moderationOpts {
    | Nullable.Value(moderationOpts) if Bindings.JsValue.isTruthy(moderationOpts) =>
      let moderation = Profile.moderate(profile, moderationOpts)
      let displayName = DisplayNames.sanitizeDisplayName(
        switch Profile.displayName(profile) {
        | Some(name) if Bindings.JsValue.isTruthy(name) => name
        | _ => Handles.sanitizeHandle(Profile.handle(profile), None, None)
        },
        Nullable.make(Profile.ui(moderation, "displayName")),
      )
      <>
        <SettingsRootUi.Avatar
          size=80.
          avatar={Profile.avatar(shadow)}
          moderation={Profile.ui(moderation, "avatar")}
          kind={avatarKind(shadow)}
          live
        />
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.gapXs,
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            RescriptUi.wFull,
            RescriptUi.ptSm,
          ])}
        >
          <RescriptUi.Text
            emoji=true
            testID="profileHeaderDisplayName"
            numberOfLines=1.
            style={Style.Array([
              Style.Object(t.atoms.text),
              gtMobile ? SettingsRootUi.text4xl : SettingsRootUi.text3xl,
              RescriptUi.fontBold,
            ])}
          >
            {React.string(displayName)}
          </RescriptUi.Text>
          <ProfileBadges profile=shadow size=#xl interactive=true />
        </Bindings.NativeView>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.leadingSnug,
            Style.Object(t.atoms.text_contrast_medium),
          ])}
        >
          {React.string(Handles.sanitizeHandle(Profile.handle(profile), Some("@"), None))}
        </RescriptUi.Text>
      </>
    | _ => React.null
    }
  })
}

module AddAccountRow = {
  type props = {}

  let make = React.component((_props: props) => {
    let {translate: l} = Lingui.useLingui()
    let {setShowLoggedOut} = SettingsRootUi.useLoggedOutViewControls()
    let closeEverything = SettingsRootUi.useCloseAllActiveElements()
    <SettingsList.PressableItemComponent
      onPress={() => {
        setShowLoggedOut(true)
        closeEverything()
      }}
      label={l(Lingui.msgTag`Add another account`)}
    >
      <SettingsList.ItemIconComponent icon=SvgIconPerson.\"PersonPlus_Stroke2_Corner2_Rounded" />
      <SettingsList.ItemTextComponent>
        {Lingui.trans(Lingui.msgTag`Add another account`)}
      </SettingsList.ItemTextComponent>
    </SettingsList.PressableItemComponent>
  })
}

module AccountRow = {
  type props = {
    profile: option<Profile.view>,
    account: BadgeUi.account,
    pendingDid: Nullable.t<string>,
    onPressSwitchAccount: (BadgeUi.account, [#Settings]) => unit,
  }

  let make = React.component(({profile, account, pendingDid, onPressSwitchAccount}: props) => {
    let {translate: l} = Lingui.useLingui()
    let t = RescriptUi.useTheme()
    let moderationOpts = ListQueryContext.useModerationOpts()
    let removePromptControl = DraftUi.usePromptControl()
    let {removeAccount} = SettingsRootUi.useSessionApi()
    let live = LiveNowState.useActorStatus(profile->Nullable.fromOption)->LiveStatusTypes.isActive
    <Bindings.NativeView style={Style.Array([RescriptUi.relative])}>
      <SettingsList.PressableItemComponent
        onPress={() =>
          if !Bindings.JsValue.isTruthy(pendingDid) {
            onPressSwitchAccount(account, #Settings)
          }}
        label={l(Lingui.msgTag`Switch account`)}
      >
        {switch (moderationOpts, profile) {
        | (Nullable.Value(moderationOpts), Some(profile))
          if Bindings.JsValue.isTruthy(moderationOpts) && Bindings.JsValue.isTruthy(profile) =>
          <SettingsRootUi.Avatar
            size=28.
            avatar={Profile.avatar(profile)}
            moderation={Profile.ui(Profile.moderate(profile, moderationOpts), "avatar")}
            kind={avatarKind(profile)}
            live
            hideLiveBadge=true
          />
        | _ =>
          <Bindings.NativeView
            style={Style.Array([Style.Object(dict{"width": Bindings.JsValue.toUnknown(28)})])}
          />
        }}
        <SettingsList.ItemTextComponent
          numberOfLines=1. style={Style.Array([SettingsRootUi.pr2xl, RescriptUi.leadingSnug])}
        >
          {React.string(Handles.sanitizeHandle(SettingsRootUi.handle(account), Some("@"), None))}
        </SettingsList.ItemTextComponent>
        {pendingDid == Nullable.make(account.did)
          ? <SettingsList.ItemIconComponent icon=AccountDataDialogsUi.loaderIcon />
          : Bindings.ReactElements.falseNode}
      </SettingsList.PressableItemComponent>
      {!Bindings.JsValue.isTruthy(pendingDid)
        ? <SettingsRootUi.MenuRoot>
            <ConvoUi.Trigger label={l(Lingui.msgTag`Account options`)}>
              {({props, state}: DmEmojiUi.triggerChild) =>
                React.jsx(
                  Bindings.NativePressable.raw,
                  dict{
                    ...props,
                    "hitSlop": Bindings.JsValue.toUnknown(FindContactsSettingsUi.hitSlop10),
                    "style": Bindings.JsValue.toUnknown(
                      Style.Array([
                        RescriptUi.absolute,
                        Style.Object(
                          dict{
                            "top": Bindings.JsValue.toUnknown(10),
                            "right": Bindings.JsValue.toUnknown(SettingsRootUi.spaceLg),
                          },
                        ),
                        RescriptUi.pXs,
                        RescriptUi.roundedFull,
                        state.hovered || state.pressed
                          ? Style.Object(t.atoms.bg_contrast_25)
                          : Style.False,
                      ]),
                    ),
                    "children": Bindings.JsValue.toUnknown(
                      <SettingsRootUi.Dots size=#md style={Style.Object(t.atoms.text)} />,
                    ),
                  },
                )}
            </ConvoUi.Trigger>
            <SettingsRootUi.MenuOuter showCancel=true>
              <ConvoUi.Item
                label={l(Lingui.msgTag`Remove account`)}
                onPress={() => BadgeUi.openDialog(removePromptControl)}
              >
                <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Remove account`)}</ConvoUi.ItemText>
                <ConvoUi.ItemIcon icon=SvgIconPerson.\"PersonX_Stroke2_Corner0_Rounded" />
              </ConvoUi.Item>
            </SettingsRootUi.MenuOuter>
          </SettingsRootUi.MenuRoot>
        : Bindings.ReactElements.falseNode}
      <SettingsRootUi.PromptBasic
        control=removePromptControl
        title={l(Lingui.msgTag`Remove from quick access?`)}
        description={l(
          Lingui.msgTag`This will remove @${Lingui.Text(
            SettingsRootUi.handle(account),
          )} from the quick access list.`,
        )}
        onConfirm={() => {
          removeAccount(account)
          FindContactsSettingsUi.showToast(l(Lingui.msgTag`Account removed from quick access`))
        }}
        confirmButtonCta={l(Lingui.msgTag`Remove`)}
        confirmButtonColor=#negative
      />
    </Bindings.NativeView>
  })
}

module DevOptions = {
  type props = {}

  let make = React.component((_props: props) => {
    let {translate: l} = Lingui.useLingui()
    let pdsClient = ListQueryContext.usePdsClient()
    let (override, setOverride) = InviteFriendsUi.usePromoStorage(
      InviteFriendsUi.device,
      ["policyUpdateDebugOverride"],
    )
    let onboardingDispatch = SettingsRootUi.useOnboardingDispatch()
    let navigation = Bindings.ReactNavigation.useNavigation()
    let {mutate: deleteChatDeclarationRecord} = SettingsRootUi.useDeleteActorDeclaration()
    let {
      tryApplyUpdate,
      restoreDefaultChannel,
      isCurrentlyRunningPullRequestDeployment,
      currentChannel,
    } = SettingsRootUi.useApplyPullRequestOTAUpdate()
    let (actyNotifNudged, setActyNotifNudged) = SettingsRootUi.useActivitySubscriptionsNudged()
    let growthbookControl = BadgeUi.useDialogControl()
    let resetOnboarding = () => {
      Bindings.ReactNavigation.dispatch(
        navigation,
        ProfileHeaderShellUi.getHomeNavigationAction(
          Bindings.ReactNavigation.getState(navigation),
          #navigate,
        ),
      )
      onboardingDispatch({kind: #start})
      FindContactsSettingsUi.showToast(l(Lingui.msgTag`Onboarding reset`))
    }
    let clearAllStorage = async () => {
      await SettingsRootUi.clearStorage()
      FindContactsSettingsUi.showToast(
        l(Lingui.msgTag`Storage cleared, you need to restart the app now.`),
      )
    }
    let onPressUnsnoozeReminder = () => {
      let lastEmailConfirm = Date.make()
      Date.setDate(lastEmailConfirm, Date.getDate(lastEmailConfirm) - 3)->ignore
      SettingsRootUi.writeReminders(
        #reminders,
        dict{
          ...SettingsRootUi.getReminders(#reminders),
          "lastEmailConfirm": Bindings.JsValue.toUnknown(Date.toISOString(lastEmailConfirm)),
        },
      )->ignore
      FindContactsSettingsUi.showToast(l(Lingui.msgTag`You probably want to restart the app now.`))
    }
    let onPressApplyOta = () =>
      Bindings.NativeApi.Alert.prompt(
        "Apply OTA",
        "Enter the channel for the OTA you wish to apply.",
        [
          {style: #cancel, text: "Cancel"},
          {
            style: #default,
            text: "Apply",
            onPress: channel =>
              tryApplyUpdate(channel->Nullable.toOption->Option.getOr(""))->ignore,
          },
        ],
        #"plain-text",
        Bindings.JsValue.isTruthy(isCurrentlyRunningPullRequestDeployment)
          ? currentChannel
          : Some("pull-request-"),
      )
    <>
      <SettingsList.PressableItemComponent
        onPress={() => Bindings.ReactNavigation.navigate(navigation, "Log")}
        label={l(Lingui.msgTag`Open system log`)}
      >
        <SettingsList.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`System log`)}
        </SettingsList.ItemTextComponent>
      </SettingsList.PressableItemComponent>
      <SettingsList.PressableItemComponent
        onPress={() => BadgeUi.openDialog(growthbookControl)}
        label={l(Lingui.msgTag`View GrowthBook information`)}
      >
        <SettingsList.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`GrowthBook`)}
        </SettingsList.ItemTextComponent>
      </SettingsList.PressableItemComponent>
      <SettingsRootUi.GrowthbookDialog control=growthbookControl />
      <SettingsList.PressableItemComponent
        onPress={() => Bindings.ReactNavigation.navigate(navigation, "Debug")}
        label={l(Lingui.msgTag`Open storybook page`)}
      >
        <SettingsList.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Storybook`)}
        </SettingsList.ItemTextComponent>
      </SettingsList.PressableItemComponent>
      <SettingsList.PressableItemComponent
        onPress={() => Bindings.ReactNavigation.navigate(navigation, "DebugMod")}
        label={l(Lingui.msgTag`Open moderation debug page`)}
      >
        <SettingsList.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Debug Moderation`)}
        </SettingsList.ItemTextComponent>
      </SettingsList.PressableItemComponent>
      <SettingsList.PressableItemComponent
        onPress={() => deleteChatDeclarationRecord()}
        label={l(Lingui.msgTag`Delete chat declaration record`)}
      >
        <SettingsList.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Delete chat declaration record`)}
        </SettingsList.ItemTextComponent>
      </SettingsList.PressableItemComponent>
      <SettingsList.PressableItemComponent
        onPress={() => resetOnboarding()} label={l(Lingui.msgTag`Reset onboarding state`)}
      >
        <SettingsList.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Reset onboarding state`)}
        </SettingsList.ItemTextComponent>
      </SettingsList.PressableItemComponent>
      <SettingsList.PressableItemComponent
        onPress=onPressUnsnoozeReminder label={l(Lingui.msgTag`Unsnooze email reminder`)}
      >
        <SettingsList.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Unsnooze email reminder`)}
        </SettingsList.ItemTextComponent>
      </SettingsList.PressableItemComponent>
      {actyNotifNudged
        ? <SettingsList.PressableItemComponent
            onPress={() => setActyNotifNudged(false)}
            label={l(Lingui.msgTag`Reset activity subscription nudge`)}
          >
            <SettingsList.ItemTextComponent>
              {Lingui.trans(Lingui.msgTag`Reset activity subscription nudge`)}
            </SettingsList.ItemTextComponent>
          </SettingsList.PressableItemComponent>
        : Bindings.ReactElements.falseNode}
      <SettingsList.PressableItemComponent
        onPress={() => clearAllStorage()->ignore} label={l(Lingui.msgTag`Clear all storage data`)}
      >
        <SettingsList.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Clear all storage data (restart after this)`)}
        </SettingsList.ItemTextComponent>
      </SettingsList.PressableItemComponent>
      {SettingsRootUi.isIOS
        ? <SettingsList.PressableItemComponent
            onPress=onPressApplyOta label={l(Lingui.msgTag`Apply Pull Request`)}
          >
            <SettingsList.ItemTextComponent>
              {Lingui.trans(Lingui.msgTag`Apply Pull Request`)}
            </SettingsList.ItemTextComponent>
          </SettingsList.PressableItemComponent>
        : React.null}
      {ContactDiscoveryUi.isNative &&
      Bindings.JsValue.isTruthy(isCurrentlyRunningPullRequestDeployment)
        ? <SettingsList.PressableItemComponent
            onPress={() => restoreDefaultChannel()->ignore}
            label={l(Lingui.msgTag`Unapply Pull Request`)}
          >
            <SettingsList.ItemTextComponent>
              {Lingui.trans(Lingui.optionalTextMsgTag`Unapply Pull Request ${currentChannel}`)}
            </SettingsList.ItemTextComponent>
          </SettingsList.PressableItemComponent>
        : React.null}
      <SettingsList.DividerComponent />
      <Bindings.NativeView style={Style.Array([SettingsRootUi.pXl, RescriptUi.gapMd])}>
        <RescriptUi.Text style={Style.Array([RescriptUi.textLg, RescriptUi.fontSemiBold])}>
          {React.string("PolicyUpdate202508 Debug")}
        </RescriptUi.Text>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.justifyBetween,
            RescriptUi.gapMd,
          ])}
        >
          <SettingsRootUi.Button
            onPress={() => setOverride(Some(!Bindings.JsValue.isTruthy(override)))}
            label="Toggle"
            color={Bindings.JsValue.isTruthy(override) ? #primary : #secondary}
            size=#small
            style={Style.Array([RescriptUi.flex1])}
          >
            <BadgeUi.ButtonText>
              {React.string(
                Bindings.JsValue.isTruthy(override) ? "Disable debug mode" : "Enable debug mode",
              )}
            </BadgeUi.ButtonText>
          </SettingsRootUi.Button>
          <SettingsRootUi.Button
            onPress={() => {
              SettingsRootUi.deviceSet(
                InviteFriendsUi.device,
                [SettingsRootUi.policyUpdateId],
                false,
              )
              RescriptAtproto.Client.call(
                pdsClient,
                Bindings.BskyPreferences.removeNuxs,
                [SettingsRootUi.policyUpdateId],
              )->ignore
              SettingsRootUi.showInfo("Done", {kind: #info})
            }}
            label="Reset policy update nux"
            color=#secondary
            size=#small
            disabled={!Bindings.JsValue.isTruthy(override)}
          >
            <BadgeUi.ButtonText>{React.string("Reset state")}</BadgeUi.ButtonText>
          </SettingsRootUi.Button>
        </Bindings.NativeView>
      </Bindings.NativeView>
      <SettingsList.DividerComponent />
    </>
  })
}

type props = {key?: string}

let \"SettingsScreen" = React.component((_props: props) => {
  let ax = PostUi.useAnalytics()
  let {translate: l} = Lingui.useLingui()
  let unreadCountQuery = ModerationInboxQueries.useModerationInboxUnreadCountQuery()
  let unreadCount =
    unreadCountQuery.data
    ->Nullable.toOption
    ->Option.flatMap(data => SettingsRootUi.unreadTotal(data.unreadCounts))
    ->Option.getOr(0.)
  let reducedMotion = Bindings.Reanimated.useReducedMotion()
  let {logoutEveryAccount} = SettingsRootUi.useSessionApi()
  let {accounts, currentAccount} = SettingsRootUi.useSession()
  let switchAccountControl = BadgeUi.useDialogControl()
  let signOutPromptControl = DraftUi.usePromptControl()
  let currentDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let {data: profile} = SettingsRootUi.useProfileQuery({did: currentDid})
  let {data: otherProfiles} = SettingsRootUi.useProfilesQuery({
    handles: accounts
    ->Array.filter(acc => Some(acc.did) != currentDid)
    ->Array.map(SettingsRootUi.handle),
  })
  let {pendingDid, onPressSwitchAccount} = SettingsRootUi.useAccountSwitcher()
  let (showAccounts, setShowAccounts) = Bindings.ReactState.BoolUpdate.useState(false)
  let (showDevOptions, setShowDevOptions) = Bindings.ReactState.BoolUpdate.useState(false)
  let findContactsEnabled = SettingsRootUi.useContactsEnabled()
  let animate = () =>
    if !reducedMotion {
      Bindings.NativeApi.LayoutAnimation.configureNext(
        Bindings.NativeApi.LayoutAnimation.easeInEaseOut,
      )
    }
  <SettingsScreenUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msgTag`Settings`)}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        <SettingsRootUi.AgeNotice
          style={Style.Array([RescriptUi.pxLg, SettingsRootUi.ptXs, SettingsRootUi.pbXl])}
        />
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.pxXl,
            RescriptUi.ptMd,
            RescriptUi.pbMd,
            RescriptUi.wFull,
            RescriptUi.gap2xs,
            RescriptUi.alignCenter,
            Style.Object(dict{"minHeight": Bindings.JsValue.toUnknown(160)}),
          ])}
        >
          {switch profile {
          | Nullable.Value(profile) if Bindings.JsValue.isTruthy(profile) =>
            <ProfilePreview profile />
          | _ => Bindings.ReactElements.FalsyChild.make(Bindings.JsValue.toUnknown(profile))
          }}
        </Bindings.NativeView>
        {accounts->Array.length > 1
          ? <>
              <SettingsList.PressableItemComponent
                label={l(Lingui.msgTag`Switch account`)}
                accessibilityHint={l(Lingui.msgTag`Shows other accounts you can switch to`)}
                onPress={() => {
                  animate()
                  setShowAccounts(Modify(s => !s))
                }}
              >
                <SettingsList.ItemIconComponent
                  icon=SvgIconPerson.\"PersonGroup_Stroke2_Corner2_Rounded"
                />
                <SettingsList.ItemTextComponent>
                  {Lingui.trans(Lingui.msgTag`Switch account`)}
                </SettingsList.ItemTextComponent>
                {showAccounts
                  ? <SettingsList.ItemIconComponent
                      icon=SvgIconChevron.\"ChevronTop_Stroke2_Corner0_Rounded" size=#md
                    />
                  : <SettingsRootUi.AvatarStack
                      profiles={accounts
                      ->Array.map(acc => acc.did)
                      ->Array.filter(did => Some(did) != currentDid)
                      ->Array.slice(~start=0, ~end=5)}
                    />}
              </SettingsList.PressableItemComponent>
              {showAccounts
                ? <>
                    <SettingsList.DividerComponent />
                    {accounts
                    ->Array.filter(acc => Some(acc.did) != currentDid)
                    ->Array.map(account =>
                      <AccountRow
                        key=account.did
                        account
                        profile={otherProfiles
                        ->Nullable.toOption
                        ->Option.flatMap(d => d.profiles->Nullable.toOption)
                        ->Option.flatMap(
                          profiles => profiles->Array.find(p => Profile.did(p) == account.did),
                        )}
                        pendingDid
                        onPressSwitchAccount={(account, logContext) =>
                          onPressSwitchAccount(account, logContext)->ignore}
                      />
                    )
                    ->React.array}
                    <AddAccountRow />
                  </>
                : Bindings.ReactElements.falseNode}
            </>
          : <AddAccountRow />}
        <SettingsList.DividerComponent />
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/settings/account")} label={l(Lingui.msgTag`Account`)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconPerson.\"Person_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Account`)}
          </SettingsList.ItemTextComponent>
        </SettingsList.LinkItemComponent>
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/settings/privacy-and-security")}
          label={l(Lingui.msgTag`Privacy and security`)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconLock.\"Lock_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Privacy and security`)}
          </SettingsList.ItemTextComponent>
        </SettingsList.LinkItemComponent>
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/moderation")}
          label={l(Lingui.msgTag`Moderation tools`)}
          accessibilityHint=?{unreadCount > 0.
            ? Some(
                Lingui.pluralText(unreadCount, {one: "# unread update", other: "# unread updates"}),
              )
            : None}
        >
          <SettingsList.ItemIconComponent
            icon=SvgIconRaisingHand.\"RaisingHand4Finger_Stroke2_Corner2_Rounded"
          />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Moderation tools`)}
          </SettingsList.ItemTextComponent>
          <SettingsList.BadgeCountComponent count=unreadCount />
        </SettingsList.LinkItemComponent>
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/settings/notifications")} label={l(Lingui.msgTag`Notifications`)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconBell.\"Bell_Stroke2_Corner0_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Notifications`)}
          </SettingsList.ItemTextComponent>
        </SettingsList.LinkItemComponent>
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/settings/content-and-media")}
          label={l(Lingui.msgTag`Content and media`)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconWindow.\"Window_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Content and media`)}
          </SettingsList.ItemTextComponent>
        </SettingsList.LinkItemComponent>
        {ContactDiscoveryUi.isNative &&
        findContactsEnabled &&
        !SettingsRootUi.enabledFeature(
          SettingsRootUi.features(ax),
          SettingsRootUi.disableContacts(SettingsRootUi.features(ax)),
        )
          ? <SettingsList.LinkItemComponent
              to={SettingsList.Path("/settings/find-contacts")}
              label={l(Lingui.msgTag`Find and invite friends`)}
            >
              <SettingsList.ItemIconComponent
                icon=SvgIconContacts.\"Contacts_Stroke2_Corner2_Rounded"
              />
              <SettingsList.ItemTextComponent>
                {Lingui.trans(Lingui.msgTag`Find and invite friends`)}
              </SettingsList.ItemTextComponent>
            </SettingsList.LinkItemComponent>
          : Bindings.ReactElements.falseNode}
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/settings/appearance")} label={l(Lingui.msgTag`Appearance`)}
        >
          <SettingsList.ItemIconComponent
            icon=SvgIconPaintRoller.\"PaintRoller_Stroke2_Corner2_Rounded"
          />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Appearance`)}
          </SettingsList.ItemTextComponent>
        </SettingsList.LinkItemComponent>
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/settings/accessibility")} label={l(Lingui.msgTag`Accessibility`)}
        >
          <SettingsList.ItemIconComponent
            icon=SvgIconAccessibility.\"Accessibility_Stroke2_Corner2_Rounded"
          />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Accessibility`)}
          </SettingsList.ItemTextComponent>
        </SettingsList.LinkItemComponent>
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/settings/language")} label={l(Lingui.msgTag`Languages`)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconEarth.\"Earth_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Languages`)}
          </SettingsList.ItemTextComponent>
        </SettingsList.LinkItemComponent>
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/settings/beta-features")} label={l(Lingui.msgTag`Beta features`)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconBeaker.\"Beaker_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Beta features`)}
          </SettingsList.ItemTextComponent>
        </SettingsList.LinkItemComponent>
        <SettingsList.PressableItemComponent
          onPress={() => Bindings.NativeApi.Linking.openURL(SettingsRootUi.helpDeskUrl)->ignore}
          label={l(Lingui.msgTag`Help`)}
          accessibilityHint={l(Lingui.msgTag`Opens helpdesk in browser`)}
        >
          <SettingsList.ItemIconComponent
            icon=SvgIconCircle.\"CircleQuestion_Stroke2_Corner2_Rounded"
          />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Help`)}
          </SettingsList.ItemTextComponent>
          <SettingsList.ChevronComponent />
        </SettingsList.PressableItemComponent>
        <SettingsList.LinkItemComponent
          to={SettingsList.Path("/settings/about")} label={l(Lingui.msgTag`About`)}
        >
          <SettingsList.ItemIconComponent
            icon=SvgIconBubble.\"BubbleInfo_Stroke2_Corner2_Rounded"
          />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`About`)}
          </SettingsList.ItemTextComponent>
        </SettingsList.LinkItemComponent>
        <SettingsList.DividerComponent />
        <SettingsList.PressableItemComponent
          destructive=true
          onPress={() => BadgeUi.openDialog(signOutPromptControl)}
          label={l(Lingui.msgTag`Sign out`)}
        >
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Sign out`)}
          </SettingsList.ItemTextComponent>
        </SettingsList.PressableItemComponent>
        {SettingsRootUi.isInternal
          ? <>
              <SettingsList.DividerComponent />
              <SettingsList.PressableItemComponent
                label={l(Lingui.msgTag`Developer options`)}
                onPress={() => {
                  animate()
                  setShowDevOptions(Modify(d => !d))
                }}
              >
                <SettingsList.ItemIconComponent
                  icon=SvgIconCode.\"CodeBrackets_Stroke2_Corner2_Rounded"
                />
                <SettingsList.ItemTextComponent>
                  {Lingui.trans(Lingui.msgTag`Developer options`)}
                </SettingsList.ItemTextComponent>
              </SettingsList.PressableItemComponent>
              {showDevOptions ? <DevOptions /> : Bindings.ReactElements.falseNode}
            </>
          : Bindings.ReactElements.falseNode}
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
    <SettingsRootUi.PromptBasic
      control=signOutPromptControl
      title={l(Lingui.msgTag`Sign out?`)}
      description={l(Lingui.msgTag`You will be signed out of all your accounts.`)}
      onConfirm={() => logoutEveryAccount(#Settings)}
      confirmButtonCta={l(Lingui.msgTag`Sign out`)}
      cancelButtonCta={l(Lingui.msgTag`Cancel`)}
      confirmButtonColor=#negative
    />
    <SettingsRootUi.SwitchAccountDialog control=switchAccountControl />
  </SettingsScreenUi.Screen>
})

let make = \"SettingsScreen"
