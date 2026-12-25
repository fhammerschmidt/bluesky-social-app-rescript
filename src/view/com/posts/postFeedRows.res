// Pure row construction shared by the independent feed screens. Keep the
// cached SDK objects intact; rows hold their original slices and items.
type item
type slice
type page
type feedback = {item: item, feedContext: Nullable.t<string>, reqId: Nullable.t<string>}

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

// Feedback is called for every list row; only these two kinds contribute.
type feedRow
@get external rowKind: feedRow => string = "type"
@get external rowSlice: feedRow => slice = "slice"
@get external rowItems: feedRow => array<item> = "items"
@get external rowContexts: feedRow => array<Nullable.t<string>> = "feedContexts"
@get external rowReqIds: feedRow => array<Nullable.t<string>> = "reqIds"
@get external items: slice => array<item> = "items"
@get external sliceKey: slice => string = "_reactKey"
@get external context: slice => Nullable.t<string> = "feedContext"
@get external reqId: slice => Nullable.t<string> = "reqId"
@get external feedPostUri: slice => string = "feedPostUri"
@get external isFallback: slice => bool = "isFallbackMarker"
@get external isIncomplete: slice => bool = "isIncompleteThread"
@get external itemUri: item => string = "uri"
@get external itemKey: item => string = "_reactKey"
@get external post: item => RescriptAtproto.PostView.t = "post"
@get external parentAuthor: item => Nullable.t<RescriptAtproto.PostView.author> = "parentAuthor"
@get external slices: page => array<slice> = "slices"
@get_index external itemAt: (array<item>, float) => Nullable.t<item> = ""
@get external length: array<'a> => float = "length"
@send external hasPressedUri: (Set.t<string>, Nullable.t<string>) => bool = "has"

let getItemsForFeedback = row =>
  if rowKind(row) == "sliceItem" {
    rowSlice(row)
    ->items
    ->Bindings.JsArray.map(item => {
      item,
      feedContext: context(rowSlice(row)),
      reqId: reqId(rowSlice(row)),
    })
  } else if rowKind(row) == "videoGridRow" {
    rowItems(row)->Bindings.JsArray.mapWithIndex((item, index) => {
      item,
      feedContext: rowContexts(row)->Array.getUnsafe(index),
      reqId: rowReqIds(row)->Array.getUnsafe(index),
    })
  } else {
    []
  }

let isThreadParentAt = (arr, index) =>
  if length(arr) == 1.0 {
    false
  } else {
    index < length(arr) - 1.0
  }

let isThreadChildAt = (arr, index) => length(arr) != 1.0 && index > 0.0

let authorDid = item => RescriptAtproto.PostView.author(post(item)).did

let sliceItem = (pressedUris, slice, index, key, showReplyTo) => {
  let uri = switch itemAt(items(slice), index) {
  | Nullable.Value(item) => Nullable.make(itemUri(item))
  | _ => Nullable.undefined
  }
  if pressedUris->hasPressedUri(uri) {
    ShowLessFollowup({key: key})
  } else {
    SliceItem({key, slice, indexInSlice: index, showReplyTo})
  }
}

let appendSliceRows = (
  rows,
  slice,
  index: float,
  lastFetchedAt: Nullable.t<float>,
  blockedAuthors,
  pressedUris,
) => {
  if isFallback(slice) {
    rows
    ->Array.push(
      FallbackMarker({
        key: `sliceFallbackMarker-${Bindings.JsValue.toString(index)}-${Bindings.JsValue.toString(
            lastFetchedAt,
          )}`,
      }),
    )
    ->ignore
  } else if (
    items(slice)->Bindings.JsArray.some(item => blockedAuthors->Array.includes(authorDid(item)))
  ) {
    ()
  } else if isIncomplete(slice) && length(items(slice)) >= 3.0 {
    let beforeLast = length(items(slice)) - 2.0
    let last = length(items(slice)) - 1.0
    rows
    ->Array.push(
      sliceItem(
        pressedUris,
        slice,
        0.0,
        itemKey(items(slice)->Bindings.JsArray.getAtNumber(0.0)),
        false,
      ),
    )
    ->ignore
    rows
    ->Array.push(
      SliceViewFullThread({
        key: `${sliceKey(slice)}-viewFullThread`,
        uri: itemUri(items(slice)->Bindings.JsArray.getAtNumber(0.0)),
      }),
    )
    ->ignore
    let key = itemKey(items(slice)->Bindings.JsArray.getAtNumber(beforeLast))
    let parentDid = switch parentAuthor(items(slice)->Bindings.JsArray.getAtNumber(beforeLast)) {
    | Nullable.Value(author) => Nullable.make(author.did)
    | _ => Nullable.undefined
    }
    let showReplyTo =
      parentDid !== Nullable.make(authorDid(items(slice)->Bindings.JsArray.getAtNumber(beforeLast)))
    rows->Array.push(sliceItem(pressedUris, slice, beforeLast, key, showReplyTo))->ignore
    rows
    ->Array.push(
      sliceItem(
        pressedUris,
        slice,
        last,
        itemKey(items(slice)->Bindings.JsArray.getAtNumber(last)),
        false,
      ),
    )
    ->ignore
  } else {
    let i = ref(0.0)
    while i.contents < length(items(slice)) {
      let key = itemKey(items(slice)->Bindings.JsArray.getAtNumber(i.contents))
      rows->Array.push(sliceItem(pressedUris, slice, i.contents, key, i.contents == 0.0))->ignore
      i := i.contents + 1.0
    }
  }
}

let appendVideoRows = (
  output,
  pages: array<page>,
  columns: float,
  sourceFeedUri,
  blockedAuthors,
) => {
  let videos = []
  for page of pages {
    for slice of slices(page) {
      switch items(slice)->Bindings.JsArray.findRaw(item => itemUri(item) == feedPostUri(slice)) {
      | Nullable.Value(item)
        if Bindings.JsValue.isTruthy(item) &&
        LexiconBindings.isType(
          LexiconBindings.videoView,
          RescriptAtproto.PostView.embed(post(item)),
        ) &&
        !(blockedAuthors->Array.includes(authorDid(item))) =>
        videos->Array.push({item, feedContext: context(slice), reqId: reqId(slice)})->ignore
      | _ => ()
      }
    }
  }
  let rows = []
  let index = ref(0.0)
  while index.contents < length(videos) {
    let video = videos->Bindings.JsArray.getAtNumber(index.contents)
    let rowItem = {item: video.item, feedContext: video.feedContext, reqId: video.reqId}
    if Float.mod(index.contents, columns) == 0.0 {
      rows->Array.push([rowItem])->ignore
    } else {
      rows->Bindings.JsArray.getAtNumber(length(rows) - 1.0)->Array.push(rowItem)->ignore
    }
    index := index.contents + 1.0
  }
  for row of rows {
    output
    ->Array.push(
      VideoGridRow({
        key: row->Bindings.JsArray.map(r => itemKey(r.item))->Bindings.JsArray.join("-"),
        items: row->Bindings.JsArray.map(r => r.item),
        sourceFeedUri,
        feedContexts: row->Bindings.JsArray.map(r => r.feedContext),
        reqIds: row->Bindings.JsArray.map(r => r.reqId),
      }),
    )
    ->ignore
  }
}
