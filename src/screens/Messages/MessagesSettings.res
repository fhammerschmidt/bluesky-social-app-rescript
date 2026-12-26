module Style = NativeStyle

type notificationPhase =
  | Failed
  | Loading
  | Ready(option<NotificationSettingsQuery.preference>)

module NotificationPreferenceSubtitle = {
  @react.component
  let make = (~phase) => {
    let theme = RescriptUi.useTheme()
    switch phase {
    | Failed =>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textSm,
          Style.Object(theme.atoms.text_contrast_medium),
          RescriptUi.leadingSnug,
        ])}
      >
        {React.jsx(Lingui.transComponent, Lingui.msgTag`Failed to load notification settings.`)}
      </RescriptUi.Text>
    | Loading =>
      <Skeleton.TextLine
        style={Style.Array([
          RescriptUi.textSm,
          Style.Object(dict{"width": JsValue.toUnknown(120)}),
        ])}
      />
    | Ready(preference) =>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textSm,
          Style.Object(theme.atoms.text_contrast_medium),
          RescriptUi.leadingSnug,
        ])}
      >
        <SettingPreview ?preference />
      </RescriptUi.Text>
    }
  }
}

let notificationPhase = (settings, name, isError) => {
  let preference =
    settings
    ->Nullable.toOption
    ->Option.flatMap(data => NotificationSettingsQuery.getPreference(data, name))
  if isError {
    Failed
  } else if !JsValue.isTruthy(settings) {
    Loading
  } else {
    Ready(preference)
  }
}

type choice = {name: ActorDeclaration.allowIncoming, label: string}

// The original compiler reads this feature gate only when its feature object changes.
// Keep this independent memo when the surrounding JSX cache is regrouped.
let useGroupChatEnabled =
  @directive("'use no memo'") features =>
    React.useMemo1(
      () => !PostUi.enabled(features, ChatCreationUi.groupChatsDisable(features)),
      [features],
    )

module Inner = {
  @react.componentWithProps
  let make = (_props: MessagesSettingsUi.screenProps) => {
    let theme = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let ageAssurance = InitiateChatFlowUi.useAgeAssurance()
    let currentAccount = ListQueryContext.useSession().currentAccount
    let {data: profile} = SettingsAccountUi.useProfileQuery({
      did: MessagesSettingsUi.did(currentAccount),
    })
    let chatSettings = NotificationSettingsQuery.useChatNotificationSettingsQuery(None)
    let data = chatSettings.data
    let chatSettingsError = chatSettings.isError
    let background = MessagesSettingsUi.useBackgroundNotificationPreferences()
    let preferences = background.preferences
    let setPref = background.setPref
    let chatDialogControl = BadgeUi.useDialogControl()
    let chatRequestDialogControl = BadgeUi.useDialogControl()
    let exportCarControl = BadgeUi.useDialogControl()
    let features = PostUi.features(analytics)
    let isGroupChatEnabled = useGroupChatEnabled(features)
    let groupInvitesLocked = ageAssurance.flags.groupChatDisabled
    let allowMessagesFromOptions: array<choice> = React.useMemo1(() => [
      {name: #all, label: l(Lingui.msg({context: "allow messages from", message: "Everyone"}))},
      {
        name: #following,
        label: l(Lingui.msg({context: "allow messages from", message: "People I follow"})),
      },
      {name: #none, label: l(Lingui.msg({context: "allow messages from", message: "No one"}))},
    ], [l])
    let allowGroupInvitesFromOptions: array<choice> = React.useMemo1(() => [
      {
        name: #all,
        label: l(Lingui.msg({context: "allow group chat invites from", message: "Everyone"})),
      },
      {
        name: #following,
        label: l(
          Lingui.msg({context: "allow group chat invites from", message: "People I follow"}),
        ),
      },
      {
        name: #none,
        label: l(Lingui.msg({context: "allow group chat invites from", message: "No one"})),
      },
    ], [l])
    let updateDeclaration = ActorDeclaration.useUpdateActorDeclaration({
      onError: _ => MessagesSettingsUi.showError(l),
    }).mutate
    let onSelectMessagesFrom = React.useCallback1(keys => {
      switch keys[0] {
      | Some(key) if JsValue.isTruthy(key) => updateDeclaration({allowIncoming: key})->ignore
      | _ => ()
      }
    }, [updateDeclaration])
    let onSelectGroupInvitesFrom = React.useCallback1(keys => {
      switch keys[0] {
      | Some(key) if JsValue.isTruthy(key) => updateDeclaration({allowGroupInvites: key})->ignore
      | _ => ()
      }
    }, [updateDeclaration])
    let onSelectSoundSetting = React.useCallback1(
      selected => setPref(#playSoundChat, selected)->ignore,
      [setPref],
    )
    let openChatSettings = React.useCallback1(
      () => BadgeUi.openDialog(chatDialogControl)->ignore,
      [chatDialogControl],
    )
    let openChatRequestSettings = React.useCallback1(
      () => BadgeUi.openDialog(chatRequestDialogControl)->ignore,
      [chatRequestDialogControl],
    )
    let openExport = React.useCallback1(
      () => BadgeUi.openDialog(exportCarControl)->ignore,
      [exportCarControl],
    )
    let directIncoming =
      profile
      ->Nullable.toOption
      ->Option.flatMap(Util.chatPrefs)
      ->Option.flatMap(chat => chat.allowIncoming->Nullable.toOption)
      ->Option.getOr("following")
    let directValues = React.useMemo1(() => [directIncoming], [directIncoming])
    let groupChat = switch profile {
    | Nullable.Value(profile) =>
      switch ProfileModeration.rawAssociated(profile) {
      | Nullable.Value(associated) => ProfileModeration.associatedChat(associated)
      | _ => Nullable.undefined
      }
    | _ => Nullable.undefined
    }
    // Preserve the original independent value-array and group-section cache:
    // ToggleGroup derives its context from the supplied array identity.
    let groupSection = ReactState.useMemo8(() =>
      isGroupChatEnabled
        ? <>
            <NativeView style={Style.Array([RescriptUi.pxXl])}>
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.pbXs,
                  RescriptUi.textMd,
                  RescriptUi.fontSemiBold,
                  Style.Object(theme.atoms.text),
                ])}
              >
                {React.jsx(Lingui.transComponent, Lingui.msgTag`Allow group chat invites from`)}
              </RescriptUi.Text>
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.pbMd,
                  RescriptUi.textSm,
                  RescriptUi.leadingSnug,
                  Style.Object(theme.atoms.text_contrast_high),
                ])}
              >
                {groupInvitesLocked
                  ? React.jsx(
                      Lingui.transComponent,
                      Lingui.msgTag`Group chats are only available to users 18 and over.`,
                    )
                  : React.jsx(
                      Lingui.transComponent,
                      Lingui.msgTag`You can continue ongoing conversations regardless of which setting you choose.`,
                    )}
              </RescriptUi.Text>
              <ToggleGroup
                disabled=groupInvitesLocked
                label={l(Lingui.msgTag`Allow group chat invites from`)}
                kind=#radio
                values={[groupInvitesLocked ? "none" : Util.resolveAllowGroupInvites(groupChat)]}
                onChange=onSelectGroupInvitesFrom
              >
                <NativeView>
                  {React.array(
                    allowGroupInvitesFromOptions->Array.map(option =>
                      <ToggleItem
                        key={option.name :> string}
                        highlightRow=true
                        name={option.name :> string}
                        label=option.label
                        children={ReactElements.RenderChild.renderer(
                          ({selected}: ToggleItem.state) =>
                            <InviteLinkUi.RadioWithLabel label=option.label selected />,
                        )}
                      />
                    ),
                  )}
                </NativeView>
              </ToggleGroup>
            </NativeView>
            <Divider style={Style.Object(dict{"marginVertical": JsValue.toUnknown(10)})} />
          </>
        : React.null
    , (
      l,
      allowGroupInvitesFromOptions,
      groupInvitesLocked,
      isGroupChatEnabled,
      onSelectGroupInvitesFrom,
      groupChat,
      theme.atoms.text,
      theme.atoms.text_contrast_high,
    ))
    <SettingsScreenUi.Screen testID="messagesSettingsScreen">
      <SettingsScreenUi.HeaderOuter>
        <SettingsScreenUi.BackButton />
        <SettingsScreenUi.HeaderContent>
          <SettingsScreenUi.TitleText>
            {React.jsx(Lingui.transComponent, Lingui.msgTag`Chat Settings`)}
          </SettingsScreenUi.TitleText>
        </SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.HeaderSlot />
      </SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.Content>
        <NativeView style={Style.Array([RescriptUi.pyXl, RescriptUi.gapMd])}>
          <NativeView style={Style.Array([RescriptUi.pxXl])}>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.pbXs,
                RescriptUi.textMd,
                RescriptUi.fontSemiBold,
                Style.Object(theme.atoms.text),
              ])}
            >
              {React.jsx(Lingui.transComponent, Lingui.msgTag`Allow direct messages from`)}
            </RescriptUi.Text>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.pbMd,
                RescriptUi.textSm,
                RescriptUi.leadingSnug,
                Style.Object(theme.atoms.text_contrast_high),
              ])}
            >
              {React.jsx(
                Lingui.transComponent,
                Lingui.msgTag`You can continue ongoing conversations regardless of which setting you choose.`,
              )}
            </RescriptUi.Text>
            <ToggleGroup
              label={l(Lingui.msgTag`Allow direct messages from`)}
              kind=#radio
              values=directValues
              onChange=onSelectMessagesFrom
            >
              <NativeView>
                {React.array(
                  allowMessagesFromOptions->Array.map(option =>
                    <ToggleItem
                      key={option.name :> string}
                      highlightRow=true
                      name={option.name :> string}
                      label=option.label
                      children={ReactElements.RenderChild.renderer(({selected}: ToggleItem.state) =>
                        <InviteLinkUi.RadioWithLabel label=option.label selected />
                      )}
                    />
                  ),
                )}
              </NativeView>
            </ToggleGroup>
          </NativeView>
          <Divider style={Style.Object(dict{"marginVertical": JsValue.toUnknown(10)})} />
          {groupSection}
          <NativeView style={Style.Array([RescriptUi.pxXl, RescriptUi.gapLg])}>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.pbXs,
                RescriptUi.textMd,
                RescriptUi.fontSemiBold,
                Style.Object(theme.atoms.text),
              ])}
            >
              {React.jsx(Lingui.transComponent, Lingui.msgTag`Notifications`)}
            </RescriptUi.Text>
            <NativePressable.HintedAction
              accessibilityRole=#button
              accessibilityLabel={l(Lingui.msgTag`Settings for notifications for new messages`)}
              accessibilityHint=None
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignStart,
                RescriptUi.justifyBetween,
                RescriptUi.gapSm,
              ])}
              onPress=openChatSettings
            >
              {React.jsx(
                SvgIconMessage.\"Message_Stroke2_Corner0_Rounded",
                dict{
                  "style": JsValue.toUnknown(
                    Style.Array([RescriptUi.mr2xs, Style.Object(theme.atoms.text)]),
                  ),
                  "size": JsValue.toUnknown("lg"),
                },
              )}
              <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.flexGrow])}>
                <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.textMd,
                    RescriptUi.fontSemiBold,
                    Style.Object(theme.atoms.text),
                  ])}
                >
                  {React.jsx(Lingui.transComponent, Lingui.msgTag`New messages`)}
                </RescriptUi.Text>
                <NotificationPreferenceSubtitle
                  phase={notificationPhase(data, #chat, chatSettingsError)}
                />
              </NativeView>
              {React.jsx(
                SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
                dict{
                  "style": JsValue.toUnknown(
                    Style.Array([RescriptUi.ml2xs, Style.Object(theme.atoms.text)]),
                  ),
                  "size": JsValue.toUnknown("lg"),
                },
              )}
            </NativePressable.HintedAction>
            <NativePressable.HintedAction
              accessibilityRole=#button
              accessibilityLabel={l(
                Lingui.msgTag`Settings for notifications for new message requests`,
              )}
              accessibilityHint=None
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignStart,
                RescriptUi.justifyBetween,
                RescriptUi.gapSm,
              ])}
              onPress=openChatRequestSettings
            >
              {React.jsx(
                SvgIconEnvelope.\"Envelope_Stroke2_Corner2_Rounded",
                dict{
                  "style": JsValue.toUnknown(
                    Style.Array([RescriptUi.mr2xs, Style.Object(theme.atoms.text)]),
                  ),
                  "size": JsValue.toUnknown("lg"),
                },
              )}
              <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.flexGrow])}>
                <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.textMd,
                    RescriptUi.fontSemiBold,
                    Style.Object(theme.atoms.text),
                  ])}
                >
                  {React.jsx(Lingui.transComponent, Lingui.msgTag`New message requests`)}
                </RescriptUi.Text>
                <NotificationPreferenceSubtitle
                  phase={notificationPhase(data, #chatRequest, chatSettingsError)}
                />
              </NativeView>
              {React.jsx(
                SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
                dict{
                  "style": JsValue.toUnknown(
                    Style.Array([RescriptUi.ml2xs, Style.Object(theme.atoms.text)]),
                  ),
                  "size": JsValue.toUnknown("lg"),
                },
              )}
            </NativePressable.HintedAction>
          </NativeView>
          <Divider style={Style.Object(dict{"marginVertical": JsValue.toUnknown(10)})} />
          {MessagesSettingsUi.isIos
            ? <>
                <NativeView style={Style.Array([RescriptUi.pxXl])}>
                  {React.jsxs(
                    ToggleItem.make,
                    {
                      label: l(Lingui.msgTag`Notification sounds`),
                      name: "playSoundChat",
                      value: preferences.playSoundChat,
                      style: Style.Array([
                        RescriptUi.flexRow,
                        RescriptUi.alignCenter,
                        RescriptUi.justifyBetween,
                      ]),
                      onChange: onSelectSoundSetting,
                      children: ReactElements.RenderChild.node(
                        React.array([
                          React.jsx(
                            SvgIconBell.\"Bell_Stroke2_Corner0_Rounded",
                            dict{
                              "style": JsValue.toUnknown(
                                Style.Array([RescriptUi.mr2xs, Style.Object(theme.atoms.text)]),
                              ),
                              "size": JsValue.toUnknown("lg"),
                            },
                          ),
                          <RescriptUi.Text
                            style={Style.Array([
                              RescriptUi.flex1,
                              RescriptUi.textMd,
                              RescriptUi.fontSemiBold,
                              Style.Object(theme.atoms.text),
                            ])}
                          >
                            {React.jsx(Lingui.transComponent, Lingui.msgTag`Notification sounds`)}
                          </RescriptUi.Text>,
                          <ToggleSwitch />,
                        ]),
                      ),
                    },
                  )}
                </NativeView>
                <Divider style={Style.Object(dict{"marginVertical": JsValue.toUnknown(10)})} />
              </>
            : ReactElements.falseNode}
          {MessagesSettingsUi.isAndroid
            ? <>
                <NativeView style={Style.Array([RescriptUi.pxXl])}>
                  <NativePressable.HintedAction
                    accessibilityRole=#button
                    accessibilityLabel={l(Lingui.msgTag`Notification sounds`)}
                    accessibilityHint={Some(
                      l(Lingui.msgTag`Opens your device's settings for chat notifications`),
                    )}
                    style={Style.Array([
                      RescriptUi.flexRow,
                      RescriptUi.alignCenter,
                      RescriptUi.justifyBetween,
                      RescriptUi.gapSm,
                    ])}
                    onPress={() =>
                      MessagesSettingsUi.openNotificationChannelSettings(
                        MessagesSettingsUi.chatChannelId,
                      )->ignore}
                  >
                    {React.jsx(
                      SvgIconBell.\"Bell_Stroke2_Corner0_Rounded",
                      dict{
                        "style": JsValue.toUnknown(
                          Style.Array([RescriptUi.mr2xs, Style.Object(theme.atoms.text)]),
                        ),
                        "size": JsValue.toUnknown("lg"),
                      },
                    )}
                    <RescriptUi.Text
                      style={Style.Array([
                        RescriptUi.flex1,
                        RescriptUi.textMd,
                        RescriptUi.fontSemiBold,
                        Style.Object(theme.atoms.text),
                      ])}
                    >
                      {React.jsx(Lingui.transComponent, Lingui.msgTag`Notification sounds`)}
                    </RescriptUi.Text>
                    {React.jsx(
                      SvgIconSquareArrowTopRight.\"SquareArrowTopRight_Stroke2_Corner0_Rounded",
                      dict{
                        "style": JsValue.toUnknown(
                          Style.Array([RescriptUi.ml2xs, Style.Object(theme.atoms.text)]),
                        ),
                        "size": JsValue.toUnknown("lg"),
                      },
                    )}
                  </NativePressable.HintedAction>
                </NativeView>
                <Divider style={Style.Object(dict{"marginVertical": JsValue.toUnknown(10)})} />
              </>
            : ReactElements.falseNode}
          <NativeView style={Style.Array([RescriptUi.pxXl])}>
            <NativePressable.HintedAction
              accessibilityRole=#button
              accessibilityLabel={l(Lingui.msgTag`Export my chat data`)}
              accessibilityHint=None
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.justifyBetween,
                RescriptUi.gapSm,
              ])}
              onPress=openExport
            >
              {React.jsx(
                SvgIconCar.\"Car_Stroke2_Corner2_Rounded",
                dict{
                  "style": JsValue.toUnknown(
                    Style.Array([RescriptUi.mr2xs, Style.Object(theme.atoms.text)]),
                  ),
                  "size": JsValue.toUnknown("lg"),
                },
              )}
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.textMd,
                  RescriptUi.fontSemiBold,
                  Style.Object(theme.atoms.text),
                ])}
              >
                {React.jsx(Lingui.transComponent, Lingui.msgTag`Export my chat data`)}
              </RescriptUi.Text>
              {React.jsx(
                SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
                dict{
                  "style": JsValue.toUnknown(
                    Style.Array([RescriptUi.ml2xs, Style.Object(theme.atoms.text)]),
                  ),
                  "size": JsValue.toUnknown("lg"),
                },
              )}
            </NativePressable.HintedAction>
          </NativeView>
          <Divider style={Style.Object(dict{"marginVertical": JsValue.toUnknown(10)})} />
        </NativeView>
      </SettingsScreenUi.Content>
      <ChatNotificationDialogs
        chatControl=chatDialogControl chatRequestControl=chatRequestDialogControl
      />
      <ExportCarDialog control=exportCarControl />
    </SettingsScreenUi.Screen>
  }
}

let \"MessagesSettingsScreenInner" = Inner.make

@react.componentWithProps
let make = (props: MessagesSettingsUi.screenProps) => {
  let {translate: l} = Lingui.useLingui()
  let ageCopy = MessagesSettingsUi.useAgeAssuranceCopy()
  let screenTitle = React.useMemo1(() => l(Lingui.msgTag`Chat settings`), [l])
  let inner = React.useMemo1(
    () => <Inner {...MessagesSettingsUi.copyScreenProps(props)} />,
    [props],
  )
  <MessagesSettingsUi.AgeRestrictedScreen screenTitle infoText=ageCopy.chatsInfoText>
    {inner}
  </MessagesSettingsUi.AgeRestrictedScreen>
}

let \"MessagesSettingsScreen" = make
