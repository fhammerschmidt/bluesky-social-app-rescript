@module("@bsky.app/expo-background-notification-handler") @scope("default")
external setBadgeCount: float => promise<unit> = "setBadgeCountAsync"

module Provider = {
  type props = {children: React.element}

  @module(
    "@bsky.app/expo-background-notification-handler/src/BackgroundNotificationHandlerProvider"
  )
  external make: React.component<props> = "BackgroundNotificationPreferencesProvider"
}
