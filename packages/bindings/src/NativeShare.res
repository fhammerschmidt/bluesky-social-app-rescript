// The native share APIs return platform-specific result objects. Keep their
// native getter and call receiver semantics while normalizing only in the app.
type result
type message = {message: string}
type url = {url: string}

@module("react-native") @scope("Share")
external shareMessage: message => promise<result> = "share"

@module("react-native") @scope("Share")
external shareUrl: url => promise<result> = "share"

@module("react-native") @scope("Share") external sharedAction: string = "sharedAction"
@get external action: result => string = "action"
@get external activityType: result => Nullable.t<string> = "activityType"

module Bluesky = {
  @module("@bsky.app/expo-bluesky-swiss-army") @scope("Share")
  external isAvailable: bool = "isAvailable"

  type result

  @module("@bsky.app/expo-bluesky-swiss-army") @scope("Share")
  external shareText: string => promise<result> = "shareText"

  @get external action: result => string = "action"
  @get external target: result => Nullable.t<string> = "target"

  @module("@bsky.app/expo-bluesky-swiss-army") @scope("Share")
  external getInstalledPackages: array<string> => promise<Nullable.t<array<string>>> =
    "getInstalledPackages"

  @module("@bsky.app/expo-bluesky-swiss-army") @scope("Share")
  external shareTextToPackage: (string, string) => promise<unknown> = "shareTextToPackage"
}
