type payload
@get external reason: payload => string = "reason"
@get external metricReason: payload => NotificationMetricPayloads.reason = "reason"
@get external recipientDid: payload => string = "recipientDid"
@get external convoId: payload => string = "convoId"
let isChatNotificationPayload: payload => bool
let isModerationNotificationPayload: payload => bool

type classification = Moderation(ModerationPush.payload) | Chat(payload) | Ordinary(payload)
let classify: payload => classification
let getNotificationPayload: ExpoNotifications.notification => Null.t<payload>
let shouldDismissPresented: ExpoNotifications.request => bool
let notificationToURL: Nullable.t<payload> => Null.t<string>
let storePayloadForAccountSwitch: option<payload> => unit
let takeStoredModerationPush: option<string> => option<ModerationPush.payload>
let takeForAccount: (option<string>, unit => bool) => option<payload>

let moderationDestination: ModerationPush.payload => NavigationActionTypes.destination<
  ModerationPush.params,
>
