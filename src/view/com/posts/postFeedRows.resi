type item
type slice
type page
type feedRow

@tag("type")
type row =
  | @as("sliceItem") SliceItem({key: string, slice: slice, indexInSlice: float, showReplyTo: bool})
  | @as("sliceViewFullThread") SliceViewFullThread({key: string, uri: string})
  | @as("showLessFollowup") ShowLessFollowup({key: string})
  | @as("fallbackMarker") FallbackMarker({key: string})
  | @as("videoGridRow")
  VideoGridRow({
      key: string,
      items: array<item>,
      sourceFeedUri: string,
      feedContexts: array<Nullable.t<string>>,
      reqIds: array<Nullable.t<string>>,
    })

type feedback = {item: item, feedContext: Nullable.t<string>, reqId: Nullable.t<string>}
let getItemsForFeedback: feedRow => array<feedback>
let isThreadParentAt: (array<'a>, float) => bool
let isThreadChildAt: (array<'a>, float) => bool

let appendSliceRows: (
  array<row>,
  slice,
  float,
  Nullable.t<float>,
  array<string>,
  Set.t<string>,
) => unit

let appendVideoRows: (array<row>, array<page>, float, string, array<string>) => unit
