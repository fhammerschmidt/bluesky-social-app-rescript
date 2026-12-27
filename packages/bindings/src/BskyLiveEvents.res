type action
@get external kind: action => string = "type"
@get external id: action => string = "id"

@obj external makeFeedAction: (~\"type": [#hideFeed | #unhideFeed], ~id: string) => action = ""

type preferences = BskyPreferences.liveEventPreferences

@module("@bsky/sdk")
external updateLiveEventPreferences: RescriptAtproto.Client.method<action, unit> =
  "updateLiveEventPreferences"

let hideFeed = id => makeFeedAction(~\"type"=#hideFeed, ~id)
