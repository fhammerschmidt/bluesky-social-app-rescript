module Expo = ExpoNotifications

/** Matches CHAT_CHANNEL_ID in the native BlueskyFirebaseMessagingDelegate. */
let \"CHAT_CHANNEL_ID" = "chat"

// The old in-app sound toggle never worked on Android. Users now configure the
// replacement chat channel in system settings.
let legacyChatChannelIds = ["chat-messages", "chat-messages-muted"]
// Deleting a group deletes its channels, so never reuse this old group ID.
let legacyChatChannelGroupId = "chat"
// Match Expo's and FCM's fallback channel to avoid two Miscellaneous channels.
let fallbackChannelId = "expo_notifications_fallback_notification_channel"
let legacyFcmFallbackChannelId = "fcm_fallback_notification_channel"
let messagesGroupId = "messages"
let activityGroupId = "activity"
let moderationGroupId = "moderation"

let setUpChatChannel = async name => {
  let _ = await Expo.setChannel(
    \"CHAT_CHANNEL_ID",
    {
      name,
      groupId: messagesGroupId,
      importance: Expo.highImportance,
      sound: "dm.mp3",
      enableVibrate: true,
      lockscreenVisibility: Expo.privateVisibility,
    },
  )
  let _ = await Promise.all(
    legacyChatChannelIds
    ->Array.map(Expo.deleteChannel)
    ->Array.concat([Expo.deleteChannelGroup(legacyChatChannelGroupId)]),
  )
}

type socialReason = [
  | #like
  | #repost
  | #reply
  | #mention
  | #quote
  | #follow
  | #"like-via-repost"
  | #"repost-via-repost"
  | #"subscribed-post"
]

/** Android preserves user sound/importance settings; the app can update localized names. */
let useNotificationChannels = () => {
  let {translate} = Lingui.useLingui()
  React.useEffect1(() => {
    if AppEnv.isAndroid {
      let messagesGroup = translate(Lingui.msgTag`Messages`)
      let chatChannel = translate(Lingui.msgTag`Chat messages`)
      let activityGroup = translate(Lingui.msgTag`Activity`)
      let socialChannels: array<(socialReason, string)> = [
        (#like, translate(Lingui.msgTag`Likes`)),
        (#repost, translate(Lingui.msgTag`Reposts`)),
        (#reply, translate(Lingui.msgTag`Replies`)),
        (#mention, translate(Lingui.msgTag`Mentions`)),
        (#quote, translate(Lingui.msgTag`Quotes`)),
        (#follow, translate(Lingui.msgTag`New followers`)),
        (#"like-via-repost", translate(Lingui.msgTag`Likes of your reposts`)),
        (#"repost-via-repost", translate(Lingui.msgTag`Reposts of your reposts`)),
        (#"subscribed-post", translate(Lingui.msgTag`Activity from others`)),
      ]
      let moderationGroup = translate(Lingui.msgTag`Moderation`)
      let moderationChannel = translate(Lingui.msgTag`Moderation updates`)
      let fallbackChannel = translate(Lingui.msgTag`Miscellaneous`)
      // Android 17 groups ungrouped channels into Other; create each group
      // before its channels so Expo does not label the group with its ID.
      let chat =
        Expo.setChannelGroup(messagesGroupId, {name: messagesGroup})->Promise.then(_ =>
          setUpChatChannel(chatChannel)
        )
      let activity = Expo.setChannelGroup(activityGroupId, {name: activityGroup})->Promise.then(_ =>
        Promise.all(
          socialChannels->Array.map(
            ((id, name)) =>
              Expo.setChannel(
                id :> string,
                {
                  name,
                  groupId: activityGroupId,
                  importance: Expo.highImportance,
                },
              ),
          ),
        )
      )
      let moderation = Expo.setChannelGroup(
        moderationGroupId,
        {name: moderationGroup},
      )->Promise.then(_ =>
        Expo.setChannel(
          "moderation-inbox",
          {
            name: moderationChannel,
            groupId: moderationGroupId,
            importance: Expo.highImportance,
            showBadge: false,
          },
        )
      )
      let fallback =
        Expo.setChannel(
          fallbackChannelId,
          {name: fallbackChannel, importance: Expo.highImportance},
        )->Promise.then(_ => Expo.deleteChannel(legacyFcmFallbackChannelId))
      JsPromise.all4((chat, activity, moderation, fallback))
      ->JsPromise.catchRaw(error =>
        NotificationLogger.error(
          NotificationLogger.logger,
          "useNotificationChannels: failed to set up channels",
          {"safeMessage": error},
        )
      )
      ->ignore
    }
    None
  }, [translate])
}

/** Open Android's channel settings, falling back to the app settings. */
let openNotificationChannelSettings = async channelId => {
  try {
    await NativeApi.Linking.sendIntent(
      "android.settings.CHANNEL_NOTIFICATION_SETTINGS",
      [
        {key: "android.provider.extra.APP_PACKAGE", value: "xyz.blueskyweb.app"},
        {key: "android.provider.extra.CHANNEL_ID", value: channelId},
      ],
    )
  } catch {
  | _ => NativeApi.Linking.openSettings()->ignore
  }
}
