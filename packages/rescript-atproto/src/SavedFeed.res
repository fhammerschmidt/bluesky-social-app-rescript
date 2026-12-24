// The SDK's saved feed records may contain additional fields; retain the
// original record when forwarding it to updateSavedFeeds.
type t
@get external value: t => string = "value"
@get external pinned: t => bool = "pinned"
