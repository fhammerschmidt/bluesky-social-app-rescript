module Style = NativeStyle
module Lingui = Bindings.Lingui
module Profile = ProfileModeration

let avatarKind = profile =>
  switch Profile.associated(profile) {
  | Some(associated) if JsValue.isTruthy(associated.labeler) => #labeler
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
    | Nullable.Value(moderationOpts) if JsValue.isTruthy(moderationOpts) =>
      let moderation = Profile.moderate(profile, moderationOpts)
      let displayName = DisplayNames.sanitizeDisplayName(
        switch Profile.displayName(profile) {
        | Some(name) if JsValue.isTruthy(name) => name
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
        <NativeView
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
        </NativeView>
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
    account: SessionAccount.t,
    pendingDid: Null.t<string>,
    onPressSwitchAccount: (SessionAccount.t, [#Settings]) => unit,
  }

  let make = React.component(({profile, account, pendingDid, onPressSwitchAccount}: props) => {
    let {translate: l} = Lingui.useLingui()
    let t = RescriptUi.useTheme()
    let moderationOpts = ListQueryContext.useModerationOpts()
    let removePromptControl = DraftUi.usePromptControl()
    let {removeAccount} = SettingsRootUi.useSessionApi()
    let live = LiveNowState.useActorStatus(profile->Nullable.fromOption)->LiveStatusTypes.isActive
    <NativeView style={Style.Array([RescriptUi.relative])}>
      <SettingsList.PressableItemComponent
        onPress={() =>
          if !JsValue.isTruthy(pendingDid) {
            onPressSwitchAccount(account, #Settings)
          }}
        label={l(Lingui.msgTag`Switch account`)}
      >
        {switch (moderationOpts, profile) {
        | (Nullable.Value(moderationOpts), Some(profile))
          if JsValue.isTruthy(moderationOpts) && JsValue.isTruthy(profile) =>
          <SettingsRootUi.Avatar
            size=28.
            avatar={Profile.avatar(profile)}
            moderation={Profile.ui(Profile.moderate(profile, moderationOpts), "avatar")}
            kind={avatarKind(profile)}
            live
            hideLiveBadge=true
          />
        | _ =>
          <NativeView style={Style.Array([Style.Object(dict{"width": JsValue.toUnknown(28)})])} />
        }}
        <SettingsList.ItemTextComponent
          numberOfLines=1. style={Style.Array([SettingsRootUi.pr2xl, RescriptUi.leadingSnug])}
        >
          {React.string(Handles.sanitizeHandle(account.handle, Some("@"), None))}
        </SettingsList.ItemTextComponent>
        {pendingDid == Null.make(account.did)
          ? <SettingsList.ItemIconComponent icon=AccountDataDialogsUi.loaderIcon />
          : ReactElements.falseNode}
      </SettingsList.PressableItemComponent>
      {!JsValue.isTruthy(pendingDid)
        ? <SettingsRootUi.MenuRoot>
            <ConvoUi.Trigger label={l(Lingui.msgTag`Account options`)}>
              {({props, state}: DmEmojiUi.triggerChild) =>
                React.jsx(
                  NativePressable.raw,
                  dict{
                    ...props,
                    "hitSlop": JsValue.toUnknown(FindContactsSettingsUi.hitSlop10),
                    "style": JsValue.toUnknown(
                      Style.Array([
                        RescriptUi.absolute,
                        Style.Object(
                          dict{
                            "top": JsValue.toUnknown(10),
                            "right": JsValue.toUnknown(SettingsRootUi.spaceLg),
                          },
                        ),
                        RescriptUi.pXs,
                        RescriptUi.roundedFull,
                        state.hovered || state.pressed
                          ? Style.Object(t.atoms.bg_contrast_25)
                          : Style.False,
                      ]),
                    ),
                    "children": JsValue.toUnknown(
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
        : ReactElements.falseNode}
      <SettingsRootUi.PromptBasic
        control=removePromptControl
        title={l(Lingui.msgTag`Remove from quick access?`)}
        description={l(
          Lingui.msgTag`This will remove @${Lingui.Text(
            account.handle,
          )} from the quick access list.`,
        )}
        onConfirm={() => {
          removeAccount(account)
          FindContactsSettingsUi.showToast(l(Lingui.msgTag`Account removed from quick access`))
        }}
        confirmButtonCta={l(Lingui.msgTag`Remove`)}
        confirmButtonColor=#negative
      />
    </NativeView>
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
    let navigation = ReactNavigation.useNavigation()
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
      ReactNavigation.dispatch(
        navigation,
        NavigationActions.getHomeNavigationAction(
          Some(ReactNavigation.getState(navigation)),
          Some(#navigate),
        ),
      )
      onboardingDispatch({kind: #start})
      FindContactsSettingsUi.showToast(l(Lingui.msgTag`Onboarding reset`))
    }
    let clearAllStorage = async () => {
      await PersistedStore.clearStorage()
      FindContactsSettingsUi.showToast(
        l(Lingui.msgTag`Storage cleared, you need to restart the app now.`),
      )
    }
    let onPressUnsnoozeReminder = () => {
      let lastEmailConfirm = Date.make()
      Date.setDate(lastEmailConfirm, Date.getDate(lastEmailConfirm) - 3)->ignore
      PersistedStore.write(
        PersistedSchema.Key.reminders,
        JsObject.copyWithOverrides(
          PersistedStore.get(PersistedSchema.Key.reminders),
          ({lastEmailConfirm: Some(Date.toISOString(lastEmailConfirm))}: PersistedSchema.reminders),
        ),
      )->ignore
      FindContactsSettingsUi.showToast(l(Lingui.msgTag`You probably want to restart the app now.`))
    }
    let onPressApplyOta = () =>
      NativeApi.Alert.prompt(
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
        JsValue.isTruthy(isCurrentlyRunningPullRequestDeployment)
          ? currentChannel
          : Some("pull-request-"),
      )
    <>
      <SettingsList.PressableItemComponent
        onPress={() => CommonRoute.navigate(navigation, Log({params: ()}))}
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
        onPress={() => CommonRoute.navigate(navigation, Debug({params: None}))}
        label={l(Lingui.msgTag`Open storybook page`)}
      >
        <SettingsList.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Storybook`)}
        </SettingsList.ItemTextComponent>
      </SettingsList.PressableItemComponent>
      <SettingsList.PressableItemComponent
        onPress={() => CommonRoute.navigate(navigation, DebugMod({params: ()}))}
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
        : ReactElements.falseNode}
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
      {AppEnv.isNative && JsValue.isTruthy(isCurrentlyRunningPullRequestDeployment)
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
      <NativeView style={Style.Array([SettingsRootUi.pXl, RescriptUi.gapMd])}>
        <RescriptUi.Text style={Style.Array([RescriptUi.textLg, RescriptUi.fontSemiBold])}>
          {React.string("PolicyUpdate202508 Debug")}
        </RescriptUi.Text>
        <NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.justifyBetween,
            RescriptUi.gapMd,
          ])}
        >
          <SettingsRootUi.Button
            onPress={() => setOverride(Some(!JsValue.isTruthy(override)))}
            label="Toggle"
            color={JsValue.isTruthy(override) ? #primary : #secondary}
            size=#small
            style={Style.Array([RescriptUi.flex1])}
          >
            <BadgeUi.ButtonText>
              {React.string(
                JsValue.isTruthy(override) ? "Disable debug mode" : "Enable debug mode",
              )}
            </BadgeUi.ButtonText>
          </SettingsRootUi.Button>
          <SettingsRootUi.Button
            onPress={() => {
              SettingsRootUi.deviceSet(InviteFriendsUi.device, [PolicyUpdate202508Config.id], false)
              RescriptAtproto.Client.call(
                pdsClient,
                BskyPreferences.removeNuxs,
                [PolicyUpdate202508Config.id],
              )->ignore
              SettingsRootUi.showInfo("Done", {kind: #info})
            }}
            label="Reset policy update nux"
            color=#secondary
            size=#small
            disabled={!JsValue.isTruthy(override)}
          >
            <BadgeUi.ButtonText>{React.string("Reset state")}</BadgeUi.ButtonText>
          </SettingsRootUi.Button>
        </NativeView>
      </NativeView>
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
  let reducedMotion = Reanimated.useReducedMotion()
  let {logoutEveryAccount} = SettingsRootUi.useSessionApi()
  let {accounts, currentAccount} = SettingsRootUi.useSession()
  let switchAccountControl = BadgeUi.useDialogControl()
  let signOutPromptControl = DraftUi.usePromptControl()
  let currentDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let profile = ProfileQueries.useProfileQuery({did: currentDid})->ReactQuery.fullDataObserved
  let otherProfiles = ProfileQueries.useProfilesQuery({
    handles: accounts
    ->Array.filter(acc => Some(acc.did) != currentDid)
    ->Array.map(account => account.handle),
  })->ReactQuery.fullDataObserved
  let {pendingDid, onPressSwitchAccount} = UseAccountSwitcher.useAccountSwitcher()
  let (showAccounts, setShowAccounts) = ReactState.BoolUpdate.useState(false)
  let (showDevOptions, setShowDevOptions) = ReactState.BoolUpdate.useState(false)
  let findContactsEnabled = SettingsRootUi.useContactsEnabled()
  let animate = () =>
    if !reducedMotion {
      NativeApi.LayoutAnimation.configureNext(NativeApi.LayoutAnimation.easeInEaseOut)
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
        <AgeAssuranceDismissibleNotice
          style={Style.Array([RescriptUi.pxLg, SettingsRootUi.ptXs, SettingsRootUi.pbXl])}
        />
        <NativeView
          style={Style.Array([
            RescriptUi.pxXl,
            RescriptUi.ptMd,
            RescriptUi.pbMd,
            RescriptUi.wFull,
            RescriptUi.gap2xs,
            RescriptUi.alignCenter,
            Style.Object(dict{"minHeight": JsValue.toUnknown(160)}),
          ])}
        >
          {switch profile {
          | Nullable.Value(profile) if JsValue.isTruthy(profile) => <ProfilePreview profile />
          | _ => ReactElements.FalsyChild.make(JsValue.toUnknown(profile))
          }}
        </NativeView>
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
                        ->Option.flatMap(d => d.profiles->Nullable.make->Nullable.toOption)
                        ->Option.flatMap(
                          profiles => profiles->Array.find(p => Profile.did(p) == account.did),
                        )}
                        pendingDid
                        onPressSwitchAccount={(account, logContext) =>
                          onPressSwitchAccount(
                            account,
                            logContext :> SessionContextTypes.loginContext,
                          )->ignore}
                      />
                    )
                    ->React.array}
                    <AddAccountRow />
                  </>
                : ReactElements.falseNode}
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
        {AppEnv.isNative &&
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
          : ReactElements.falseNode}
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
          onPress={() => NativeApi.Linking.openURL(SettingsRootUi.helpDeskUrl)->ignore}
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
              {showDevOptions ? <DevOptions /> : ReactElements.falseNode}
            </>
          : ReactElements.falseNode}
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
    <SwitchAccount control=switchAccountControl />
  </SettingsScreenUi.Screen>
})

let make = \"SettingsScreen"
