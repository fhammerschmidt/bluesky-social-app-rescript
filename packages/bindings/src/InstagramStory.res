@module("@bsky.app/expo-bluesky-swiss-army") @scope("InstagramStory")
external isAvailable: unit => promise<bool> = "isAvailable"

type shareOptions = {appId: string, backgroundImage: string}

@module("@bsky.app/expo-bluesky-swiss-army") @scope("InstagramStory")
external share: shareOptions => promise<unit> = "share"
