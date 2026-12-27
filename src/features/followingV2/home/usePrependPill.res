type author = Presentation.author
type offer = {keys: array<string>, count: int, authors: array<author>}
type liveOffer = {topKey: option<string>, authors: array<author>}
type page = V2PostFeedTypes.page
type row = PostFeedRows.row

// Row planning bridges both feeds and remains opaque to avoid an initialization
// cycle; both actual query implementations now share this slice representation.
external feedSlice: PostFeedRows.slice => FeedPostSelection.t = "%identity"
let faceLimit = 3

let faceOf = (slice: FeedPostSelection.t) => {
  let? Some(item) = slice.items->Array.find(item => item.uri === slice.feedPostUri)
  let author = PostModeration.author(item.post)
  let did = ProfileModeration.did(author)
  let avatar = ProfileModeration.avatar(author)
  let ui = ProfileModeration.ui(item.moderation, "avatar")
  switch avatar {
  | Nullable.Value(avatar)
    if avatar !== "" && !ProfileModeration.blur(ui) && !ProfileModeration.filter(ui) =>
    Some(({did, avatar}: author))
  | _ => None
  }
}

// Snapshots only the rows actually rendered from the staged page.
let getPrependOffer = (rows: array<row>, page: page) => {
  let slices = Set.fromArray(page.slices)
  let counted = Set.make()
  let keys = []
  let authors: array<author> = []
  for row of Array.asIterable(rows) {
    switch row {
    | PostFeedRows.SliceItem({key, slice})
      if JsValue.isTruthy(slice) && slices->Set.has(feedSlice(slice)) =>
      let slice = feedSlice(slice)
      keys->Array.push(key)
      if !(counted->Set.has(slice)) {
        counted->Set.add(slice)->ignore
        switch faceOf(slice) {
        | Some(face)
          if authors->Array.length < faceLimit &&
            !(authors->Array.some(author => author.did === face.did)) =>
          authors->Array.push(face)
        | _ => ()
        }
      }
    | _ => ()
    }
  }
  let count = Set.size(counted)
  count === 0 ? None : Some({keys, count, authors})
}

// The offer's count remains fixed; its visible faces can only disappear.
let livePrependOffer = (offer: offer, rows: array<row>) => {
  let keys = Set.fromArray(offer.keys)
  let faces = Set.make()
  let topKey = ref(None)
  for row of Array.asIterable(rows) {
    switch row {
    | PostFeedRows.SliceItem({key, slice}) if JsValue.isTruthy(slice) && keys->Set.has(key) =>
      if topKey.contents === None {
        topKey := Some(key)
      }
      faceOf(feedSlice(slice))->Option.forEach(face => faces->Set.add(face.did)->ignore)
    | _ => ()
    }
  }
  {
    topKey: topKey.contents,
    authors: offer.authors->Array.filter(author => faces->Set.has(author.did)),
  }
}

type props = {
  enabled: bool,
  isActive: bool,
  staged: option<V2PostFeedCache.stagedPage>,
  rows: array<row>,
  pages: option<array<page>>,
  offsetY: Reanimated.sharedValue<float>,
  scrollToTop: unit => unit,
  onRead: unit => unit,
}

type snapshot = {fetchedAt: float, offer: option<offer>}
type result = {visible: bool, count: int, authors: array<author>, onPress: unit => unit}

let usePrependPill = (
  {enabled, isActive, staged, rows, pages, offsetY, scrollToTop, onRead}: props,
) => {
  let (snapshot, setSnapshot) = ReactState.useOptionalDispatchState()
  let page = switch (staged, pages->Option.flatMap(pages => pages->Array.get(0))) {
  | (Some(staged), Some(top)) if top.fetchedAt === staged.fetchedAt => Some(top)
  | _ => None
  }
  switch (page, staged) {
  | (Some(page), Some(staged))
    if enabled &&
    staged.offered &&
    snapshot->Option.map(snapshot => snapshot.fetchedAt) !== Some(page.fetchedAt) =>
    ReactState.dispatchValue(setSnapshot)(
      Some({fetchedAt: page.fetchedAt, offer: getPrependOffer(rows, page)}),
    )
  | _ => ()
  }
  let offer = switch (page, snapshot) {
  | (Some(page), Some(snapshot)) if page.fetchedAt === snapshot.fetchedAt => snapshot.offer
  | _ => None
  }
  let live = offer->Option.map(offer => livePrependOffer(offer, rows))

  (
    {
      visible: enabled &&
      isActive &&
      staged->Option.map(staged => staged.offered)->Option.getOr(false) &&
      live->Option.map(live => live.topKey !== None)->Option.getOr(false),
      count: snapshot
      ->Option.flatMap(snapshot => snapshot.offer)
      ->Option.map(offer => offer.count)
      ->Option.getOr(0),
      authors: live->Option.map(live => live.authors)->Option.getOr([]),
      onPress: () => {
        if Reanimated.get(offsetY) <= UseSettleAtTop.\"SETTLE_AT_TOP_LIMIT" {
          onRead()
        }
        scrollToTop()
      },
    }: result
  )
}
