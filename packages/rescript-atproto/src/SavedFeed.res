// The SDK's saved feed records may contain additional fields; retain the
// original record when forwarding it to updateSavedFeeds.
type t
@get external value: t => string = "value"
@get external id: t => string = "id"
@get external pinned: t => bool = "pinned"

type input = {@as("type") kind: [#feed | #list], value: string, pinned: bool}
@get external kind: t => string = "type"

// A complete saved-feed entry sent to overwriteSavedFeeds.
type write = {
  @as("type") kind: [#feed | #list | #timeline],
  value: string,
  pinned: bool,
  id: string,
}

// Native SDK records retain enumerable extra fields and symbol keys when pinning.
module Pinning: {
  let withPinned: (t, bool) => t
  let togglePinned: t => t
} = {
  external fields: t => dict<unknown> = "%identity"
  external asSaved: dict<unknown> => t = "%identity"
  external boolAsUnknown: bool => unknown = "%identity"
  let withPinned = (feed, pinned) => asSaved(dict{...fields(feed), "pinned": boolAsUnknown(pinned)})
  // The original row spread reads enumerable fields before evaluating !feed.pinned.
  let togglePinned = feed => asSaved(dict{...fields(feed), "pinned": boolAsUnknown(!pinned(feed))})
}

let withPinned = Pinning.withPinned
let togglePinned = Pinning.togglePinned
