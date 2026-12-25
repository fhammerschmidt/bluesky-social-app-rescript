type interestsInput = {tags: array<string>}

@module("@bsky/sdk")
external setInterestsPref: RescriptAtproto.Client.method<interestsInput, unknown> =
  "setInterestsPref"

@module("@bsky/sdk")
external removeNuxs: RescriptAtproto.Client.method<array<string>, unknown> = "removeNuxs"

@module("@bsky/sdk")
external overwriteSavedFeeds: RescriptAtproto.Client.method<
  array<RescriptAtproto.SavedFeed.write>,
  unknown,
> = "overwriteSavedFeeds"
