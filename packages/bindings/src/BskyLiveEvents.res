type action
@get external kind: action => string = "type"
@get external id: action => string = "id"

@obj external makeFeedAction: (~\"type": [#hideFeed | #unhideFeed], ~id: string) => action = ""

type preferences = {hideAllFeeds: bool, hiddenFeedIds: array<string>}
type result = {liveEventPreferences: preferences}

@module("@bsky/sdk")
external updateLiveEventPreferences: RescriptAtproto.Client.method<action, unit> =
  "updateLiveEventPreferences"

@module("@bsky/sdk")
external getPreferences: RescriptAtproto.Client.method<unit, result> = "getPreferences"

let hideFeed = id => makeFeedAction(~\"type"=#hideFeed, ~id)
