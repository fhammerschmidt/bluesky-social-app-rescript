@module("@bsky.app/expo-background-notification-handler") @scope("default")
external setBadgeCount: float => promise<unit> = "setBadgeCountAsync"
