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
type response = {notification: notification}

@module("expo-notifications") @return(nullable)
external getLastNotificationResponse: unit => option<response> = "getLastNotificationResponse"

@module("expo-notifications")
external clearLastNotificationResponse: unit => unit = "clearLastNotificationResponse"
