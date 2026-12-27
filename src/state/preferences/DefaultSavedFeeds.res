// The public configuration is typed; preserve extra enumerable fields and
// native/web spread semantics when passing an existing record to the SDK.
type config = {@as("type") kind: [#feed | #timeline], value: string, pinned: bool}
@module("#/lib/constants") external discover: config = "DISCOVER_SAVED_FEED"
@module("#/lib/constants") external timeline: config = "TIMELINE_SAVED_FEED"
@module("#/lib/constants") external video: config = "VIDEO_SAVED_FEED"

// The only construction is a native spread of the typed config plus a generated id.
external fields: config => dict<unknown> = "%identity"
external written: dict<unknown> => RescriptAtproto.SavedFeed.write = "%identity"

let withId = feed =>
  written(dict{...fields(feed), "id": JsValue.toUnknown(RescriptAtproto.Tid.nextString())})
