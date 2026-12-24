module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/lib/appState") external useAppState: unit => string = "useAppState"

let rqkey = ["notification-permissions"]

let getPermission = async () =>
  if isWeb {
    Nullable.null
  } else {
    let response = await Bindings.ExpoNotifications.getPermissionsAsync()
    Nullable.make(response)
  }

let requestPermission = async (permissions, queryClient) => {
  if !isWeb {
    switch permissions {
    | Nullable.Value(permissions) if permissions.Bindings.ExpoNotifications.canAskAgain =>
      // Explicit defaults are needed when provideAppNotificationSettings is passed.
      let response = await Bindings.ExpoNotifications.requestPermissionsAsync({
        ios: {
          allowAlert: true,
          allowBadge: true,
          allowSound: true,
          provideAppNotificationSettings: true,
        },
      })
      queryClient->Bindings.ReactQuery.setQueryData(rqkey, response)->ignore
    | _ =>
      if isAndroid {
        try {
          await Bindings.NativeApi.Linking.sendIntent(
            "android.settings.APP_NOTIFICATION_SETTINGS",
            [{key: "android.provider.extra.APP_PACKAGE", value: "xyz.blueskyweb.app"}],
          )
        } catch {
        | _ => Bindings.NativeApi.Linking.openSettings()->ignore
        }
      } else if isIos {
        Bindings.NativeApi.Linking.openSettings()->ignore
      }
    }
  }
}

let preference = (settings, name: NotificationPreferencesUi.name) =>
  settings->Nullable.toOption->Option.flatMap(data => data->Dict.get(name :> string))

let row = (control, label, icon, title, settings, name, ~chatError=false) =>
  <SettingsList.PressableItemComponent
    label
    onPress={ActivityNotificationUi.openCallback(control)}
    contentContainerStyle={Style.Array([SettingsAccountUi.alignStart])}
  >
    <SettingsList.ItemIconComponent icon />
    <ItemTextWithSubtitle
      titleText=title
      subtitleText={chatError
        ? Lingui.trans(Lingui.msg({message: "Failed to load notification settings."}))
        : <SettingPreview preference=?{preference(settings, name)} />}
      showSkeleton={settings->Nullable.isNullable && !chatError}
    />
  </SettingsList.PressableItemComponent>

type props = {key?: string}

let \"NotificationSettingsScreen" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let {data: settings, isError} = NotificationPreferencesUi.useDefaultNotificationSettingsQuery()
  let {
    data: chatSettings,
    isError: chatError,
  } = NotificationPreferencesUi.useDefaultChatNotificationSettingsQuery()
  let likeDialogControl = BadgeUi.useDialogControl()
  let followDialogControl = BadgeUi.useDialogControl()
  let replyDialogControl = BadgeUi.useDialogControl()
  let mentionDialogControl = BadgeUi.useDialogControl()
  let quoteDialogControl = BadgeUi.useDialogControl()
  let repostDialogControl = BadgeUi.useDialogControl()
  let likeRepostDialogControl = BadgeUi.useDialogControl()
  let repostRepostDialogControl = BadgeUi.useDialogControl()
  let chatDialogControl = BadgeUi.useDialogControl()
  let chatRequestDialogControl = BadgeUi.useDialogControl()
  let miscDialogControl = BadgeUi.useDialogControl()
  let {data: permissions, refetch} = Bindings.ReactQuery.useNullableQueryWithRefetch({
    queryKey: rqkey,
    queryFn: getPermission,
  })
  let appState = useAppState()
  React.useEffect2(() => {
    if appState == "active" {
      refetch()->ignore
    }
    None
  }, (appState, refetch))
  <SettingsScreenUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Notification Settings"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        {switch permissions {
        | Nullable.Value(permissions) if !permissions.granted =>
          <>
            <SettingsList.PressableItemComponent
              label={l(Lingui.msgTag`Enable push notifications`)}
              onPress={() => requestPermission(Nullable.make(permissions), queryClient)->ignore}
            >
              <SettingsList.ItemIconComponent
                icon=SvgIconHaptic.\"Haptic_Stroke2_Corner2_Rounded"
              />
              <SettingsList.ItemTextComponent>
                {Lingui.trans(Lingui.msg({message: "Enable push notifications"}))}
              </SettingsList.ItemTextComponent>
            </SettingsList.PressableItemComponent>
            <SettingsList.DividerComponent />
          </>
        | _ => React.null
        }}
        {isError
          ? <Bindings.NativeView style={Style.Array([SettingsAccountUi.pxLg, RescriptUi.pbMd])}>
              <SettingsActivityUi.Error kind=#error>
                {Lingui.trans(Lingui.msg({message: "Failed to load notification settings."}))}
              </SettingsActivityUi.Error>
            </Bindings.NativeView>
          : React.null}
        <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
          {row(
            likeDialogControl,
            l(Lingui.msgTag`Settings for like notifications`),
            SvgIconHeart2.\"Heart2_Stroke2_Corner0_Rounded",
            Lingui.trans(Lingui.msg({message: "Likes"})),
            settings,
            #like,
          )}
          {row(
            followDialogControl,
            l(Lingui.msgTag`Settings for new follower notifications`),
            SvgIconPerson.\"PersonPlus_Stroke2_Corner2_Rounded",
            Lingui.trans(Lingui.msg({message: "New followers"})),
            settings,
            #follow,
          )}
          {row(
            replyDialogControl,
            l(Lingui.msgTag`Settings for reply notifications`),
            SvgIconBubble.\"Bubble_Stroke2_Corner2_Rounded",
            Lingui.trans(Lingui.msg({message: "Replies"})),
            settings,
            #reply,
          )}
          {row(
            mentionDialogControl,
            l(Lingui.msgTag`Settings for mention notifications`),
            SvgIconAt.\"At_Stroke2_Corner2_Rounded",
            Lingui.trans(Lingui.msg({message: "Mentions"})),
            settings,
            #mention,
          )}
          {row(
            quoteDialogControl,
            l(Lingui.msgTag`Settings for quote notifications`),
            SvgIconQuote.\"CloseQuote_Stroke2_Corner0_Rounded",
            Lingui.trans(Lingui.msg({message: "Quotes"})),
            settings,
            #quote,
          )}
          {row(
            repostDialogControl,
            l(Lingui.msgTag`Settings for repost notifications`),
            SvgIconRepost.\"Repost_Stroke2_Corner2_Rounded",
            Lingui.trans(Lingui.msg({message: "Reposts"})),
            settings,
            #repost,
          )}
          <SettingsList.LinkItemComponent
            label={l(Lingui.msgTag`Settings for activity from others`)}
            to={SettingsList.Route({screen: #ActivityNotificationSettings})}
            contentContainerStyle={Style.Array([SettingsAccountUi.alignStart])}
          >
            <SettingsList.ItemIconComponent
              icon=SvgIconBellRinging.\"BellRinging_Stroke2_Corner0_Rounded"
            />
            <ItemTextWithSubtitle
              titleText={Lingui.trans(Lingui.msg({message: "Activity from others"}))}
              subtitleText={<SettingPreview preference=?{preference(settings, #subscribedPost)} />}
              showSkeleton={settings->Nullable.isNullable}
            />
          </SettingsList.LinkItemComponent>
          {row(
            likeRepostDialogControl,
            l(Lingui.msgTag`Settings for notifications for likes of your reposts`),
            SvgIconHeart2.\"LikeRepost_Stroke2_Corner2_Rounded",
            Lingui.trans(Lingui.msg({message: "Likes of your reposts"})),
            settings,
            #likeViaRepost,
          )}
          {row(
            repostRepostDialogControl,
            l(Lingui.msgTag`Settings for notifications for reposts of your reposts`),
            SvgIconRepost.\"RepostRepost_Stroke2_Corner2_Rounded",
            Lingui.trans(Lingui.msg({message: "Reposts of your reposts"})),
            settings,
            #repostViaRepost,
          )}
          {row(
            chatDialogControl,
            l(Lingui.msgTag`Settings for notifications for new messages`),
            SvgIconMessage.\"Message_Stroke2_Corner0_Rounded",
            Lingui.trans(Lingui.msg({message: "New messages"})),
            chatSettings,
            #chat,
            ~chatError,
          )}
          {row(
            chatRequestDialogControl,
            l(Lingui.msgTag`Settings for notifications for new message requests`),
            SvgIconEnvelope.\"Envelope_Stroke2_Corner2_Rounded",
            Lingui.trans(Lingui.msg({message: "New message requests"})),
            chatSettings,
            #chatRequest,
            ~chatError,
          )}
          {
            /* Multiple settings are updated together; show the same representative value as before. */
          }
          {row(
            miscDialogControl,
            l(Lingui.msgTag`Settings for notifications for everything else`),
            SvgIconShapes.\"Shapes_Stroke2_Corner0_Rounded",
            Lingui.trans(Lingui.msg({message: "Everything else"})),
            settings,
            #starterpackJoined,
          )}
        </Bindings.NativeView>
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
    <NotificationSettingsDialog
      control=likeDialogControl
      name=#like
      icon=SvgIconHeart2.\"Heart2_Stroke2_Corner0_Rounded"
      titleText={Lingui.trans(Lingui.msg({message: "Likes"}))}
      subtitleText={Lingui.trans(
        Lingui.msg({message: "Get notifications when people like your posts."}),
      )}
    />
    <NotificationSettingsDialog
      control=followDialogControl
      name=#follow
      icon=SvgIconPerson.\"PersonPlus_Stroke2_Corner2_Rounded"
      titleText={Lingui.trans(Lingui.msg({message: "New followers"}))}
      subtitleText={Lingui.trans(
        Lingui.msg({message: "Get notifications when people follow you."}),
      )}
    />
    <NotificationSettingsDialog
      control=replyDialogControl
      name=#reply
      icon=SvgIconBubble.\"Bubble_Stroke2_Corner2_Rounded"
      titleText={Lingui.trans(Lingui.msg({message: "Replies"}))}
      subtitleText={Lingui.trans(
        Lingui.msg({message: "Get notifications when people reply to your posts."}),
      )}
    />
    <NotificationSettingsDialog
      control=mentionDialogControl
      name=#mention
      icon=SvgIconAt.\"At_Stroke2_Corner2_Rounded"
      titleText={Lingui.trans(Lingui.msg({message: "Mentions"}))}
      subtitleText={Lingui.trans(
        Lingui.msg({message: "Get notifications when people mention you."}),
      )}
    />
    <NotificationSettingsDialog
      control=quoteDialogControl
      name=#quote
      icon=SvgIconQuote.\"CloseQuote_Stroke2_Corner0_Rounded"
      titleText={Lingui.trans(Lingui.msg({message: "Quotes"}))}
      subtitleText={Lingui.trans(
        Lingui.msg({message: "Get notifications when people quote your posts."}),
      )}
    />
    <NotificationSettingsDialog
      control=repostDialogControl
      name=#repost
      icon=SvgIconRepost.\"Repost_Stroke2_Corner2_Rounded"
      titleText={Lingui.trans(Lingui.msg({message: "Reposts"}))}
      subtitleText={Lingui.trans(
        Lingui.msg({message: "Get notifications when people repost your posts."}),
      )}
    />
    <NotificationSettingsDialog
      control=likeRepostDialogControl
      name=#likeViaRepost
      icon=SvgIconHeart2.\"LikeRepost_Stroke2_Corner2_Rounded"
      titleText={Lingui.trans(Lingui.msg({message: "Likes of your reposts"}))}
      subtitleText={Lingui.trans(
        Lingui.msg({message: "Get notifications when people like your reposts."}),
      )}
    />
    <NotificationSettingsDialog
      control=repostRepostDialogControl
      name=#repostViaRepost
      icon=SvgIconRepost.\"RepostRepost_Stroke2_Corner2_Rounded"
      titleText={Lingui.trans(Lingui.msg({message: "Reposts of your reposts"}))}
      subtitleText={Lingui.trans(
        Lingui.msg({message: "Get notifications when people repost your reposts."}),
      )}
    />
    <ChatNotificationDialogs
      chatControl=chatDialogControl chatRequestControl=chatRequestDialogControl
    />
    <NotificationSettingsDialog
      control=miscDialogControl
      name=#starterpackJoined
      syncOthers={[#verified, #unverified]}
      icon=SvgIconShapes.\"Shapes_Stroke2_Corner0_Rounded"
      titleText={Lingui.trans(Lingui.msg({message: "Everything else"}))}
      subtitleText={Lingui.trans(
        Lingui.msg({
          message: "Get notifications for Starter Pack joins, verification, and other activity.",
        }),
      )}
      allowDisableInApp=false
    />
  </SettingsScreenUi.Screen>
})
