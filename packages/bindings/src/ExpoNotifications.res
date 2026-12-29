// Preserve the native permission response object when storing it in React Query.
type permissionStatus = [#granted | #denied | #undetermined]
type permissions = {granted: bool, canAskAgain: bool, status?: permissionStatus}

type iosOptions = {
  allowAlert: bool,
  allowBadge: bool,
  allowSound: bool,
  provideAppNotificationSettings: bool,
}

type requestOptions = {ios: iosOptions}

@module("expo-notifications")
external getPermissionsAsync: unit => promise<permissions> = "getPermissionsAsync"

@module("expo-notifications")
external requestPermissionsAsync: requestOptions => promise<permissions> = "requestPermissionsAsync"

// Native push token passed through to the registration service.
type devicePushToken

// The Expo SDK validates/decodes notification payloads in the application.
type notification
type response = {notification: notification, actionIdentifier: string}

@module("expo-notifications") @return(nullable)
external getLastNotificationResponse: unit => option<response> = "getLastNotificationResponse"

@module("expo-notifications")
external clearLastNotificationResponse: unit => unit = "clearLastNotificationResponse"

type content
type request = {identifier: string, trigger: Nullable.t<unknown>, content: content}
@get external request: notification => request = "request"
@get external notificationDate: notification => float = "date"
@get external contentData: content => Nullable.t<unknown> = "data"
@get external triggerType: unknown => string = "type"
@get external triggerPayload: unknown => Nullable.t<unknown> = "payload"

type behavior = {
  shouldShowBanner: bool,
  shouldShowList: bool,
  shouldPlaySound: bool,
  shouldSetBadge: bool,
}

type handler = {handleNotification: notification => promise<behavior>}

@module("expo-notifications")
external setNotificationHandler: handler => unit = "setNotificationHandler"

type subscription

@module("expo-notifications")
external addResponseListener: (response => unit) => subscription =
  "addNotificationResponseReceivedListener"

@send external removeSubscription: subscription => unit = "remove"
@module("expo-notifications") external defaultActionIdentifier: string = "DEFAULT_ACTION_IDENTIFIER"

@module("expo-notifications")
external dismissNotification: string => promise<unit> = "dismissNotificationAsync"

@module("expo-notifications")
external getPresentedNotifications: unit => promise<array<notification>> =
  "getPresentedNotificationsAsync"

@get external tokenData: devicePushToken => string = "data"

@module("expo-notifications")
external getDevicePushToken: unit => promise<option<devicePushToken>> = "getDevicePushTokenAsync"

@module("expo-notifications")
external addPushTokenListener: (devicePushToken => unit) => subscription = "addPushTokenListener"

@module("expo-notifications") external getBadgeCount: unit => promise<float> = "getBadgeCountAsync"
@module("expo-notifications") external setBadgeCount: float => promise<bool> = "setBadgeCountAsync"

type importance
type visibility
type channel
type channelGroup

@module("expo-notifications") @scope("AndroidImportance")
external highImportance: importance = "HIGH"

@module("expo-notifications") @scope("AndroidNotificationVisibility")
external privateVisibility: visibility = "PRIVATE"

type channelConfig = {
  name: string,
  groupId?: string,
  importance: importance,
  sound?: string,
  enableVibrate?: bool,
  lockscreenVisibility?: visibility,
  showBadge?: bool,
}

type groupConfig = {name: string}

@module("expo-notifications")
external setChannelGroup: (string, groupConfig) => promise<Null.t<channelGroup>> =
  "setNotificationChannelGroupAsync"

@module("expo-notifications")
external setChannel: (string, channelConfig) => promise<Null.t<channel>> =
  "setNotificationChannelAsync"

@module("expo-notifications")
external deleteChannel: string => promise<unit> = "deleteNotificationChannelAsync"

@module("expo-notifications")
external deleteChannelGroup: string => promise<unit> = "deleteNotificationChannelGroupAsync"
