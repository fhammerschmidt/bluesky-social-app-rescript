module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module U = RescriptUi
module Ui = SettingsRootUi
module S = SettingsList
module Profile = Bindings.ProfileModeration

let avatarKind = profile =>
  switch Profile.associated(profile) {
  | Some(associated) if Bindings.JsValue.isTruthy(associated.labeler) => #labeler
  | _ => #user
  }

module ProfilePreview = {
  type props = {profile: Profile.view}

  let make = React.component(({profile}: props) => {
    let t = U.useTheme()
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
        <Ui.Avatar
          size=80.
          avatar={Profile.avatar(shadow)}
          moderation={Profile.ui(moderation, "avatar")}
          kind={avatarKind(shadow)}
          live
        />
        <Bindings.NativeView
          style={Style.Array([U.flexRow, U.gapXs, U.alignCenter, U.justifyCenter, U.wFull, U.ptSm])}
        >
          <U.Text
            emoji=true
            testID="profileHeaderDisplayName"
            numberOfLines=1.
            style={Style.Array([
              Style.Object(t.atoms.text),
              gtMobile ? Ui.text4xl : Ui.text3xl,
              U.fontBold,
            ])}
          >
            {React.string(displayName)}
          </U.Text>
          <ProfileBadges profile=shadow size=#xl interactive=true />
        </Bindings.NativeView>
        <U.Text
          style={Style.Array([U.textMd, U.leadingSnug, Style.Object(t.atoms.text_contrast_medium)])}
        >
          {React.string(Handles.sanitizeHandle(Profile.handle(profile), Some("@"), None))}
        </U.Text>
      </>
    | _ => React.null
    }
  })
}

module AddAccountRow = {
  type props = {}

  let make = React.component((_props: props) => {
    let {translate: l} = Lingui.useLingui()
    let {setShowLoggedOut} = Ui.useLoggedOutViewControls()
    let closeEverything = Ui.useCloseAllActiveElements()
    <S.PressableItemComponent
      onPress={() => {
        setShowLoggedOut(true)
        closeEverything()
      }}
      label={l(Lingui.msgTag`Add another account`)}
    >
      <S.ItemIconComponent icon=SvgIconPerson.\"PersonPlus_Stroke2_Corner2_Rounded" />
      <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Add another account`)}</S.ItemTextComponent>
    </S.PressableItemComponent>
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
    let t = U.useTheme()
    let moderationOpts = ListQueryContext.useModerationOpts()
    let removePromptControl = DraftUi.usePromptControl()
    let {removeAccount} = Ui.useSessionApi()
    let live = LiveNowState.useActorStatus(profile->Nullable.fromOption)->LiveStatusTypes.isActive
    <Bindings.NativeView style={Style.Array([U.relative])}>
      <S.PressableItemComponent
        onPress={() =>
          if !Bindings.JsValue.isTruthy(pendingDid) {
            onPressSwitchAccount(account, #Settings)
          }}
        label={l(Lingui.msgTag`Switch account`)}
      >
        {switch (moderationOpts, profile) {
        | (Nullable.Value(moderationOpts), Some(profile))
          if Bindings.JsValue.isTruthy(moderationOpts) && Bindings.JsValue.isTruthy(profile) =>
          <Ui.Avatar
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
        <S.ItemTextComponent numberOfLines=1. style={Style.Array([Ui.pr2xl, U.leadingSnug])}>
          {React.string(Handles.sanitizeHandle(Ui.handle(account), Some("@"), None))}
        </S.ItemTextComponent>
        {pendingDid == Nullable.make(account.did)
          ? <S.ItemIconComponent icon=AccountDataDialogsUi.loaderIcon />
          : Bindings.ReactElements.falseNode}
      </S.PressableItemComponent>
      {!Bindings.JsValue.isTruthy(pendingDid)
        ? <Ui.MenuRoot>
            <ConvoUi.Trigger label={l(Lingui.msgTag`Account options`)}>
              {({props, state}: DmEmojiUi.triggerChild) =>
                React.jsx(
                  Bindings.NativePressable.raw,
                  dict{
                    ...props,
                    "hitSlop": Bindings.JsValue.toUnknown(FindContactsSettingsUi.hitSlop10),
                    "style": Bindings.JsValue.toUnknown(
                      Style.Array([
                        U.absolute,
                        Style.Object(
                          dict{
                            "top": Bindings.JsValue.toUnknown(10),
                            "right": Bindings.JsValue.toUnknown(Ui.spaceLg),
                          },
                        ),
                        U.pXs,
                        U.roundedFull,
                        state.hovered || state.pressed
                          ? Style.Object(t.atoms.bg_contrast_25)
                          : Style.False,
                      ]),
                    ),
                    "children": Bindings.JsValue.toUnknown(
                      <Ui.Dots size=#md style={Style.Object(t.atoms.text)} />,
                    ),
                  },
                )}
            </ConvoUi.Trigger>
            <Ui.MenuOuter showCancel=true>
              <ConvoUi.Item
                label={l(Lingui.msgTag`Remove account`)}
                onPress={() => BadgeUi.openDialog(removePromptControl)}
              >
                <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Remove account`)}</ConvoUi.ItemText>
                <ConvoUi.ItemIcon icon=SvgIconPerson.\"PersonX_Stroke2_Corner0_Rounded" />
              </ConvoUi.Item>
            </Ui.MenuOuter>
          </Ui.MenuRoot>
        : Bindings.ReactElements.falseNode}
      <Ui.PromptBasic
        control=removePromptControl
        title={l(Lingui.msgTag`Remove from quick access?`)}
        description={l(
          Lingui.msgTag`This will remove @${Lingui.Text(
            Ui.handle(account),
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
    let onboardingDispatch = Ui.useOnboardingDispatch()
    let navigation = Bindings.ReactNavigation.useNavigation()
    let {mutate: deleteChatDeclarationRecord} = Ui.useDeleteActorDeclaration()
    let {
      tryApplyUpdate,
      restoreDefaultChannel,
      isCurrentlyRunningPullRequestDeployment,
      currentChannel,
    } = Ui.useApplyPullRequestOTAUpdate()
    let (actyNotifNudged, setActyNotifNudged) = Ui.useActivitySubscriptionsNudged()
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
      await Ui.clearStorage()
      FindContactsSettingsUi.showToast(
        l(Lingui.msgTag`Storage cleared, you need to restart the app now.`),
      )
    }
    let onPressUnsnoozeReminder = () => {
      let lastEmailConfirm = Date.make()
      Date.setDate(lastEmailConfirm, Date.getDate(lastEmailConfirm) - 3)->ignore
      Ui.writeReminders(
        #reminders,
        dict{
          ...Ui.getReminders(#reminders),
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
      <S.PressableItemComponent
        onPress={() => Bindings.ReactNavigation.navigate(navigation, "Log")}
        label={l(Lingui.msgTag`Open system log`)}
      >
        <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`System log`)}</S.ItemTextComponent>
      </S.PressableItemComponent>
      <S.PressableItemComponent
        onPress={() => BadgeUi.openDialog(growthbookControl)}
        label={l(Lingui.msgTag`View GrowthBook information`)}
      >
        <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`GrowthBook`)}</S.ItemTextComponent>
      </S.PressableItemComponent>
      <Ui.GrowthbookDialog control=growthbookControl />
      <S.PressableItemComponent
        onPress={() => Bindings.ReactNavigation.navigate(navigation, "Debug")}
        label={l(Lingui.msgTag`Open storybook page`)}
      >
        <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Storybook`)}</S.ItemTextComponent>
      </S.PressableItemComponent>
      <S.PressableItemComponent
        onPress={() => Bindings.ReactNavigation.navigate(navigation, "DebugMod")}
        label={l(Lingui.msgTag`Open moderation debug page`)}
      >
        <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Debug Moderation`)}</S.ItemTextComponent>
      </S.PressableItemComponent>
      <S.PressableItemComponent
        onPress={() => deleteChatDeclarationRecord()}
        label={l(Lingui.msgTag`Delete chat declaration record`)}
      >
        <S.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Delete chat declaration record`)}
        </S.ItemTextComponent>
      </S.PressableItemComponent>
      <S.PressableItemComponent
        onPress={() => resetOnboarding()} label={l(Lingui.msgTag`Reset onboarding state`)}
      >
        <S.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Reset onboarding state`)}
        </S.ItemTextComponent>
      </S.PressableItemComponent>
      <S.PressableItemComponent
        onPress=onPressUnsnoozeReminder label={l(Lingui.msgTag`Unsnooze email reminder`)}
      >
        <S.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Unsnooze email reminder`)}
        </S.ItemTextComponent>
      </S.PressableItemComponent>
      {actyNotifNudged
        ? <S.PressableItemComponent
            onPress={() => setActyNotifNudged(false)}
            label={l(Lingui.msgTag`Reset activity subscription nudge`)}
          >
            <S.ItemTextComponent>
              {Lingui.trans(Lingui.msgTag`Reset activity subscription nudge`)}
            </S.ItemTextComponent>
          </S.PressableItemComponent>
        : Bindings.ReactElements.falseNode}
      <S.PressableItemComponent
        onPress={() => clearAllStorage()->ignore} label={l(Lingui.msgTag`Clear all storage data`)}
      >
        <S.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Clear all storage data (restart after this)`)}
        </S.ItemTextComponent>
      </S.PressableItemComponent>
      {Ui.isIOS
        ? <S.PressableItemComponent
            onPress=onPressApplyOta label={l(Lingui.msgTag`Apply Pull Request`)}
          >
            <S.ItemTextComponent>
              {Lingui.trans(Lingui.msgTag`Apply Pull Request`)}
            </S.ItemTextComponent>
          </S.PressableItemComponent>
        : React.null}
      {ContactDiscoveryUi.isNative &&
      Bindings.JsValue.isTruthy(isCurrentlyRunningPullRequestDeployment)
        ? <S.PressableItemComponent
            onPress={() => restoreDefaultChannel()->ignore}
            label={l(Lingui.msgTag`Unapply Pull Request`)}
          >
            <S.ItemTextComponent>
              {Lingui.trans(Lingui.optionalTextMsgTag`Unapply Pull Request ${currentChannel}`)}
            </S.ItemTextComponent>
          </S.PressableItemComponent>
        : React.null}
      <S.DividerComponent />
      <Bindings.NativeView style={Style.Array([Ui.pXl, U.gapMd])}>
        <U.Text style={Style.Array([U.textLg, U.fontSemiBold])}>
          {React.string("PolicyUpdate202508 Debug")}
        </U.Text>
        <Bindings.NativeView
          style={Style.Array([U.flexRow, U.alignCenter, U.justifyBetween, U.gapMd])}
        >
          <Ui.Button
            onPress={() => setOverride(Some(!Bindings.JsValue.isTruthy(override)))}
            label="Toggle"
            color={Bindings.JsValue.isTruthy(override) ? #primary : #secondary}
            size=#small
            style={Style.Array([U.flex1])}
          >
            <BadgeUi.ButtonText>
              {React.string(
                Bindings.JsValue.isTruthy(override) ? "Disable debug mode" : "Enable debug mode",
              )}
            </BadgeUi.ButtonText>
          </Ui.Button>
          <Ui.Button
            onPress={() => {
              Ui.deviceSet(InviteFriendsUi.device, [Ui.policyUpdateId], false)
              RescriptAtproto.Client.call(
                pdsClient,
                Bindings.BskyPreferences.removeNuxs,
                [Ui.policyUpdateId],
              )->ignore
              Ui.showInfo("Done", {kind: #info})
            }}
            label="Reset policy update nux"
            color=#secondary
            size=#small
            disabled={!Bindings.JsValue.isTruthy(override)}
          >
            <BadgeUi.ButtonText>{React.string("Reset state")}</BadgeUi.ButtonText>
          </Ui.Button>
        </Bindings.NativeView>
      </Bindings.NativeView>
      <S.DividerComponent />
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
    ->Option.flatMap(data => Ui.unreadTotal(data.unreadCounts))
    ->Option.getOr(0.)
  let reducedMotion = Bindings.Reanimated.useReducedMotion()
  let {logoutEveryAccount} = Ui.useSessionApi()
  let {accounts, currentAccount} = Ui.useSession()
  let switchAccountControl = BadgeUi.useDialogControl()
  let signOutPromptControl = DraftUi.usePromptControl()
  let currentDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let {data: profile} = Ui.useProfileQuery({did: currentDid})
  let {data: otherProfiles} = Ui.useProfilesQuery({
    handles: accounts->Array.filter(acc => Some(acc.did) != currentDid)->Array.map(Ui.handle),
  })
  let {pendingDid, onPressSwitchAccount} = Ui.useAccountSwitcher()
  let (showAccounts, setShowAccounts) = Bindings.ReactState.BoolUpdate.useState(false)
  let (showDevOptions, setShowDevOptions) = Bindings.ReactState.BoolUpdate.useState(false)
  let findContactsEnabled = Ui.useContactsEnabled()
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
      <S.ContainerComponent>
        <Ui.AgeNotice style={Style.Array([U.pxLg, Ui.ptXs, Ui.pbXl])} />
        <Bindings.NativeView
          style={Style.Array([
            U.pxXl,
            U.ptMd,
            U.pbMd,
            U.wFull,
            U.gap2xs,
            U.alignCenter,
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
              <S.PressableItemComponent
                label={l(Lingui.msgTag`Switch account`)}
                accessibilityHint={l(Lingui.msgTag`Shows other accounts you can switch to`)}
                onPress={() => {
                  animate()
                  setShowAccounts(Modify(s => !s))
                }}
              >
                <S.ItemIconComponent icon=SvgIconPerson.\"PersonGroup_Stroke2_Corner2_Rounded" />
                <S.ItemTextComponent>
                  {Lingui.trans(Lingui.msgTag`Switch account`)}
                </S.ItemTextComponent>
                {showAccounts
                  ? <S.ItemIconComponent
                      icon=SvgIconChevron.\"ChevronTop_Stroke2_Corner0_Rounded" size=#md
                    />
                  : <Ui.AvatarStack
                      profiles={accounts
                      ->Array.map(acc => acc.did)
                      ->Array.filter(did => Some(did) != currentDid)
                      ->Array.slice(~start=0, ~end=5)}
                    />}
              </S.PressableItemComponent>
              {showAccounts
                ? <>
                    <S.DividerComponent />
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
        <S.DividerComponent />
        <S.LinkItemComponent to={S.Path("/settings/account")} label={l(Lingui.msgTag`Account`)}>
          <S.ItemIconComponent icon=SvgIconPerson.\"Person_Stroke2_Corner2_Rounded" />
          <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Account`)}</S.ItemTextComponent>
        </S.LinkItemComponent>
        <S.LinkItemComponent
          to={S.Path("/settings/privacy-and-security")}
          label={l(Lingui.msgTag`Privacy and security`)}
        >
          <S.ItemIconComponent icon=SvgIconLock.\"Lock_Stroke2_Corner2_Rounded" />
          <S.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Privacy and security`)}
          </S.ItemTextComponent>
        </S.LinkItemComponent>
        <S.LinkItemComponent
          to={S.Path("/moderation")}
          label={l(Lingui.msgTag`Moderation tools`)}
          accessibilityHint=?{unreadCount > 0.
            ? Some(
                Lingui.pluralText(unreadCount, {one: "# unread update", other: "# unread updates"}),
              )
            : None}
        >
          <S.ItemIconComponent
            icon=SvgIconRaisingHand.\"RaisingHand4Finger_Stroke2_Corner2_Rounded"
          />
          <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Moderation tools`)}</S.ItemTextComponent>
          <S.BadgeCountComponent count=unreadCount />
        </S.LinkItemComponent>
        <S.LinkItemComponent
          to={S.Path("/settings/notifications")} label={l(Lingui.msgTag`Notifications`)}
        >
          <S.ItemIconComponent icon=SvgIconBell.\"Bell_Stroke2_Corner0_Rounded" />
          <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Notifications`)}</S.ItemTextComponent>
        </S.LinkItemComponent>
        <S.LinkItemComponent
          to={S.Path("/settings/content-and-media")} label={l(Lingui.msgTag`Content and media`)}
        >
          <S.ItemIconComponent icon=SvgIconWindow.\"Window_Stroke2_Corner2_Rounded" />
          <S.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Content and media`)}
          </S.ItemTextComponent>
        </S.LinkItemComponent>
        {ContactDiscoveryUi.isNative &&
        findContactsEnabled &&
        !Ui.enabledFeature(Ui.features(ax), Ui.disableContacts(Ui.features(ax)))
          ? <S.LinkItemComponent
              to={S.Path("/settings/find-contacts")}
              label={l(Lingui.msgTag`Find and invite friends`)}
            >
              <S.ItemIconComponent icon=SvgIconContacts.\"Contacts_Stroke2_Corner2_Rounded" />
              <S.ItemTextComponent>
                {Lingui.trans(Lingui.msgTag`Find and invite friends`)}
              </S.ItemTextComponent>
            </S.LinkItemComponent>
          : Bindings.ReactElements.falseNode}
        <S.LinkItemComponent
          to={S.Path("/settings/appearance")} label={l(Lingui.msgTag`Appearance`)}
        >
          <S.ItemIconComponent icon=SvgIconPaintRoller.\"PaintRoller_Stroke2_Corner2_Rounded" />
          <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Appearance`)}</S.ItemTextComponent>
        </S.LinkItemComponent>
        <S.LinkItemComponent
          to={S.Path("/settings/accessibility")} label={l(Lingui.msgTag`Accessibility`)}
        >
          <S.ItemIconComponent icon=SvgIconAccessibility.\"Accessibility_Stroke2_Corner2_Rounded" />
          <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Accessibility`)}</S.ItemTextComponent>
        </S.LinkItemComponent>
        <S.LinkItemComponent to={S.Path("/settings/language")} label={l(Lingui.msgTag`Languages`)}>
          <S.ItemIconComponent icon=SvgIconEarth.\"Earth_Stroke2_Corner2_Rounded" />
          <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Languages`)}</S.ItemTextComponent>
        </S.LinkItemComponent>
        <S.LinkItemComponent
          to={S.Path("/settings/beta-features")} label={l(Lingui.msgTag`Beta features`)}
        >
          <S.ItemIconComponent icon=SvgIconBeaker.\"Beaker_Stroke2_Corner2_Rounded" />
          <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Beta features`)}</S.ItemTextComponent>
        </S.LinkItemComponent>
        <S.PressableItemComponent
          onPress={() => Bindings.NativeApi.Linking.openURL(Ui.helpDeskUrl)->ignore}
          label={l(Lingui.msgTag`Help`)}
          accessibilityHint={l(Lingui.msgTag`Opens helpdesk in browser`)}
        >
          <S.ItemIconComponent icon=SvgIconCircle.\"CircleQuestion_Stroke2_Corner2_Rounded" />
          <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Help`)}</S.ItemTextComponent>
          <S.ChevronComponent />
        </S.PressableItemComponent>
        <S.LinkItemComponent to={S.Path("/settings/about")} label={l(Lingui.msgTag`About`)}>
          <S.ItemIconComponent icon=SvgIconBubble.\"BubbleInfo_Stroke2_Corner2_Rounded" />
          <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`About`)}</S.ItemTextComponent>
        </S.LinkItemComponent>
        <S.DividerComponent />
        <S.PressableItemComponent
          destructive=true
          onPress={() => BadgeUi.openDialog(signOutPromptControl)}
          label={l(Lingui.msgTag`Sign out`)}
        >
          <S.ItemTextComponent>{Lingui.trans(Lingui.msgTag`Sign out`)}</S.ItemTextComponent>
        </S.PressableItemComponent>
        {Ui.isInternal
          ? <>
              <S.DividerComponent />
              <S.PressableItemComponent
                label={l(Lingui.msgTag`Developer options`)}
                onPress={() => {
                  animate()
                  setShowDevOptions(Modify(d => !d))
                }}
              >
                <S.ItemIconComponent icon=SvgIconCode.\"CodeBrackets_Stroke2_Corner2_Rounded" />
                <S.ItemTextComponent>
                  {Lingui.trans(Lingui.msgTag`Developer options`)}
                </S.ItemTextComponent>
              </S.PressableItemComponent>
              {showDevOptions ? <DevOptions /> : Bindings.ReactElements.falseNode}
            </>
          : Bindings.ReactElements.falseNode}
      </S.ContainerComponent>
    </SettingsScreenUi.Content>
    <Ui.PromptBasic
      control=signOutPromptControl
      title={l(Lingui.msgTag`Sign out?`)}
      description={l(Lingui.msgTag`You will be signed out of all your accounts.`)}
      onConfirm={() => logoutEveryAccount(#Settings)}
      confirmButtonCta={l(Lingui.msgTag`Sign out`)}
      cancelButtonCta={l(Lingui.msgTag`Cancel`)}
      confirmButtonColor=#negative
    />
    <Ui.SwitchAccountDialog control=switchAccountControl />
  </SettingsScreenUi.Screen>
})

let make = \"SettingsScreen"
