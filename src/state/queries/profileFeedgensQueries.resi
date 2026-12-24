type page
@get external pageFeeds: page => array<RescriptAtproto.FeedView.t> = "feeds"
let \"RQKEY_ROOT": string
let \"RQKEY": string => array<string>
type options = {enabled: option<bool>}

let useProfileFeedgensQuery: (
  string,
  Nullable.t<options>,
) => Bindings.ReactQuery.infiniteQueryResult<page>
