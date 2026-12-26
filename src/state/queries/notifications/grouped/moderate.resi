type notificationModerationArgs = {
  moderationOpts: option<ProfileModeration.options>,
  hiddenReplyUris: Set.t<string>,
}

let moderateNotification: (
  GroupedNotificationTypes.notificationView,
  notificationModerationArgs,
) => option<GroupedNotificationTypes.notificationView>

let isActorHidden: (GroupedNotificationTypes.profile, option<ProfileModeration.options>) => bool
