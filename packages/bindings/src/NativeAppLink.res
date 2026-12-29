@module("@bsky.app/expo-bluesky-swiss-army") @scope("AppLink")
external tryOpen: string => promise<bool> = "tryOpen"
