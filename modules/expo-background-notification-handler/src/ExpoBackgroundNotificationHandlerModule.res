@module("expo-modules-core")
external requireNativeModule: string => NotificationHandlerTypes.handler = "requireNativeModule"

let backgroundNotificationHandler = requireNativeModule("ExpoBackgroundNotificationHandler")
let \"BackgroundNotificationHandler" = backgroundNotificationHandler
