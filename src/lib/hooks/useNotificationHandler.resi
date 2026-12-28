let useNotificationsHandler: unit => unit
let storePayloadForAccountSwitch: option<NotificationPayload.payload> => unit
let takeStoredModerationPush: option<string> => option<ModerationPush.payload>
let getNotificationPayload: ExpoNotifications.notification => Null.t<NotificationPayload.payload>
let isChatNotificationPayload: NotificationPayload.payload => bool
let isModerationNotificationPayload: NotificationPayload.payload => bool
let notificationToURL: Nullable.t<NotificationPayload.payload> => Null.t<string>
