module Lingui = Bindings.Lingui

type feedNameSource = {displayName: string, uri: string}
type savedFeed = {value: string}
@module("#/lib/constants") external timelineSavedFeed: savedFeed = "TIMELINE_SAVED_FEED"
@module("#/lib/constants") external discoverFeedUri: string = "DISCOVER_FEED_URI"

let getLocalizedFeedName = (feed, i18n) =>
  if feed.uri == timelineSavedFeed.value {
    i18n->Lingui.translate(Lingui.msg({message: "Following", context: "feed-name"}))
  } else if feed.uri == discoverFeedUri {
    i18n->Lingui.translate(Lingui.msg({message: "Discover", context: "feed-name"}))
  } else {
    feed.displayName
  }

// An SDK generator view has the two existing name-source fields. Preserve the
// original object and its lazy property reads rather than rebuilding a record.
external feedViewSource: RescriptAtproto.FeedView.t => feedNameSource = "%identity"
let getLocalizedFeedViewName = (feed, i18n) => getLocalizedFeedName(feedViewSource(feed), i18n)
