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

@module("@bsky/sdk/utils")
external nuxSchema: ZodSchema.t = "nuxSchema"

@module("@bsky/sdk")
external upsertNux: RescriptAtproto.Client.method<dict<unknown>, unknown> = "upsertNux"
