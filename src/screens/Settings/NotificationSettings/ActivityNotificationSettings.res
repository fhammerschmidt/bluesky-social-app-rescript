module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration

let activitySubscription = profile =>
  switch Profile.viewer(profile) {
  | Nullable.Value(viewer) => Profile.activitySubscription(viewer)
  | _ => Nullable.undefined
  }

module ActivitySubscriptionCard = {
  type props = {profile: Profile.view, moderationOpts: Profile.options}

  let make = React.component(({profile: profileUnshadowed, moderationOpts}: props) => {
    let profile = ActivityNotificationUi.useProfileShadow(profileUnshadowed)
    let control = BadgeUi.useDialogControl()
    let {translate: l} = Lingui.useLingui()
    let t = RescriptUi.useTheme()
    let preview = React.useMemo2(() => {
      switch activitySubscription(profile) {
      | Nullable.Value(sub) if sub.post && sub.reply => l(Lingui.msgTag`Posts, Replies`)
      | Nullable.Value(sub) if sub.post => l(Lingui.msgTag`Posts`)
      | Nullable.Value(sub) if sub.reply => l(Lingui.msgTag`Replies`)
      | _ => l(Lingui.msgTag`None`)
      }
    }, (l, activitySubscription(profile)))
    <Bindings.NativeView
      style={Style.Array([
        SettingsList.pyMd,
        SettingsAccountUi.pxXl,
        SettingsList.borderT,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <VerificationUi.CardOuter>
        <VerificationUi.CardHeader>
          <ActivityNotificationUi.CardAvatar profile moderationOpts />
          <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
            <ActivityNotificationUi.CardNameAndHandle profile moderationOpts inline=true />
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.leadingSnug,
                Style.Object(t.atoms.text_contrast_medium),
              ])}
            >
              {React.string(preview)}
            </RescriptUi.Text>
          </Bindings.NativeView>
          <ActivityNotificationUi.EditButton
            label={l(
              Lingui.msgTag`Edit notifications from ${Lingui.Text(
                CreateSanitizedDisplayName.createSanitizedDisplayName(
                  profile,
                  None,
                  Nullable.undefined,
                ),
              )}`,
            )}
            size=#small
            color=#primary
            variant=#solid
            onPress={ActivityNotificationUi.openCallback(control)}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Edit"}))}</BadgeUi.ButtonText>
          </ActivityNotificationUi.EditButton>
        </VerificationUi.CardHeader>
      </VerificationUi.CardOuter>
      <ActivityNotificationUi.SubscribeDialog control profile moderationOpts includeProfile=true />
    </Bindings.NativeView>
  })
}

let keyExtractor = Profile.did

type props = {key?: string}

let \"ActivityNotificationSettingsScreen" = React.component((_props: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {
    data: preferences,
    isError: isPreferencesError,
  } = NotificationPreferencesUi.useDefaultNotificationSettingsQuery()
  let moderationOpts = PostUi.useModerationOpts()
  let {
    data: subscriptions,
    isPending,
    isError: isSubscriptionsError,
    error,
    isFetchingNextPage,
    fetchNextPage,
    hasNextPage,
  } = ActivityNotificationUi.useActivitySubscriptionsQuery()
  let items = React.useMemo1(() =>
    switch subscriptions {
    | Nullable.Value(subscriptions) =>
      subscriptions.ActivityNotificationUi.pages->Array.flatMap(page => page.subscriptions)
    | _ => []
    }
  , [subscriptions])
  let renderItem = React.useCallback1(({item}: ActivityNotificationUi.List.item) =>
    switch moderationOpts {
    | Nullable.Value(moderationOpts) => <ActivitySubscriptionCard profile=item moderationOpts />
    | _ => React.null
    }
  , [moderationOpts])
  let onEndReached = React.useCallback4(() => {
    if !(isFetchingNextPage || !hasNextPage || isSubscriptionsError) {
      fetchNextPage()
      ->Bindings.JsPromise.catchRaw(
        error =>
          ActivityNotificationUi.logError(
            "Failed to load more activity subscriptions",
            {message: error},
          ),
      )
      ->ignore
    }
  }, (isFetchingNextPage, hasNextPage, isSubscriptionsError, fetchNextPage))
  <SettingsScreenUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Notifications"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <ActivityNotificationUi.List
      listHeaderComponent={<SettingsList.ContainerComponent>
        <SettingsList.ItemComponent style={Style.Array([SettingsAccountUi.alignStart])}>
          <SettingsList.ItemIconComponent
            icon=SvgIconBellRinging.\"BellRinging_Stroke2_Corner0_Rounded"
          />
          <ItemTextWithSubtitle
            bold=true
            titleText={React.string(l(Lingui.msgTag`Activity from others`))}
            subtitleText={React.string(
              l(Lingui.msgTag`Get notified about posts and replies from accounts you choose.`),
            )}
          />
        </SettingsList.ItemComponent>
        {isPreferencesError
          ? <Bindings.NativeView
              style={Style.Array([SettingsAccountUi.pxXl, SettingsActivityUi.ptMd])}
            >
              <SettingsActivityUi.Error kind=#error>
                {Lingui.trans(Lingui.msg({message: "Failed to load notification settings."}))}
              </SettingsActivityUi.Error>
            </Bindings.NativeView>
          : <Bindings.NativeView style={Style.Array([SettingsAccountUi.pxXl])}>
              <PreferenceControls
                name=#subscribedPost
                preference=?{preferences
                ->Nullable.toOption
                ->Option.flatMap(data => data->Dict.get("subscribedPost"))}
              />
            </Bindings.NativeView>}
      </SettingsList.ContainerComponent>}
      data=items
      keyExtractor
      renderItem
      onEndReached
      onEndReachedThreshold=4.
      listEmptyComponent={Bindings.JsValue.isTruthy(error)
        ? None
        : Some(
            <Bindings.NativeView style={Style.Array([SettingsAccountUi.pxXl, SettingsList.pyMd])}>
              {!isPending
                ? <ActivityNotificationUi.TipOuter kind=#tip>
                    <SettingsAccountUi.Admonition.Row>
                      <SettingsAccountUi.Admonition.Icon />
                      <SettingsAccountUi.Admonition.Content>
                        <SettingsAccountUi.Admonition.Text>
                          {Lingui.transWithComponents(
                            Lingui.msg({
                              message: "Enable notifications for an account by visiting their profile and pressing the <0>bell icon</0> <1/>.",
                            }),
                            dict{
                              "0": <Bindings.NativeControls.StyledText
                                style={Style.Array([
                                  RescriptUi.fontSemiBold,
                                  Style.Object(t.atoms.text_contrast_high),
                                ])}
                              >
                                {React.null}
                              </Bindings.NativeControls.StyledText>,
                              "1": React.jsx(
                                SvgIconBellRinging.\"BellRinging_Filled_Corner0_Rounded",
                                dict{
                                  "size": Bindings.JsValue.toUnknown("xs"),
                                  "style": Bindings.JsValue.toUnknown(t.atoms.text_contrast_high),
                                },
                              ),
                            },
                          )}
                        </SettingsAccountUi.Admonition.Text>
                        <SettingsAccountUi.Admonition.Text>
                          {Lingui.transWithComponents(
                            Lingui.msg({
                              message: "If you want to restrict who can receive notifications for your account's activity, you can change this in <0>Settings → Privacy and Security</0>.",
                            }),
                            dict{
                              "0": <ActivityNotificationUi.PrivacyLink
                                label={l(Lingui.msgTag`Privacy and Security settings`)}
                                to={SettingsList.Route({screen: #ActivityPrivacySettings})}
                                style={Style.Array([RescriptUi.fontSemiBold])}
                              >
                                {React.null}
                              </ActivityNotificationUi.PrivacyLink>,
                            },
                          )}
                        </SettingsAccountUi.Admonition.Text>
                      </SettingsAccountUi.Admonition.Content>
                    </SettingsAccountUi.Admonition.Row>
                  </ActivityNotificationUi.TipOuter>
                : <Bindings.NativeView
                    style={Style.Array([
                      RescriptUi.flex1,
                      RescriptUi.alignCenter,
                      ActivityNotificationUi.ptXl,
                    ])}
                  >
                    <ActivityNotificationUi.Loader size=#lg />
                  </Bindings.NativeView>}
            </Bindings.NativeView>,
          )}
      listFooterComponent={React.jsx(
        Lists.\"ListFooter",
        {
          style: Style.Array([
            items->Array.length == 0 ? ActivityNotificationUi.borderTransparent : Style.False,
          ]),
          isFetchingNextPage,
          error: Nullable.make(ActivityNotificationUi.cleanError(error)),
          onRetry: fetchNextPage,
          hasNextPage,
        },
      )}
      windowSize=11.
    />
  </SettingsScreenUi.Screen>
})
