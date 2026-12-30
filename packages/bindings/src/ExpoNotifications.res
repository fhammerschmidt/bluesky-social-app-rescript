// Preserve the native permission response object when storing it in React Query.
type permissions = {granted: bool, canAskAgain: bool}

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
