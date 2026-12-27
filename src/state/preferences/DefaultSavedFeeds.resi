type config = {@as("type") kind: [#feed | #timeline], value: string, pinned: bool}
@module("#/lib/constants") external discover: config = "DISCOVER_SAVED_FEED"
@module("#/lib/constants") external timeline: config = "TIMELINE_SAVED_FEED"
@module("#/lib/constants") external video: config = "VIDEO_SAVED_FEED"

let withId: config => RescriptAtproto.SavedFeed.write
