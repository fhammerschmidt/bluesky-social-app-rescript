type interestsInput = {tags: array<string>}

@module("@bsky/sdk")
external setInterestsPref: RescriptAtproto.Client.method<interestsInput, unknown> =
  "setInterestsPref"

@module("@bsky/sdk")
external removeNuxs: RescriptAtproto.Client.method<array<string>, unknown> = "removeNuxs"

@module("@bsky/sdk")
external overwriteSavedFeeds: RescriptAtproto.Client.method<
  array<RescriptAtproto.SavedFeed.write>,
  unit,
> = "overwriteSavedFeeds"

@module("@bsky/sdk/utils")
external nuxSchema: ZodSchema.t = "nuxSchema"

@module("@bsky/sdk")
external upsertNux: RescriptAtproto.Client.method<dict<unknown>, unknown> = "upsertNux"

type declaredAge = {isOverAge18: bool, isOverAge16: bool, isOverAge13: bool}
type liveEventPreferences = {hideAllFeeds: bool, hiddenFeedIds: array<string>}

type preferences = {
  birthDate: Nullable.t<Date.t>,
  declaredAge: Nullable.t<declaredAge>,
  liveEventPreferences: liveEventPreferences,
}

@module("@bsky/sdk")
external getPreferences: RescriptAtproto.Client.method<unit, preferences> = "getPreferences"

// Initial account preferences set a real Date value.
type personalDetails = {birthDate: Date.t}

@module("@bsky/sdk")
external setPersonalDetails: RescriptAtproto.Client.method<personalDetails, unit> =
  "setPersonalDetails"
