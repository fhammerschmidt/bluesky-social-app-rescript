module Types = V2PostFeedTypes
type tunedPage = {page: Types.rawPage, selected: Types.page}
type run = {args: FeedPostSelection.args, tuned: array<tunedPage>}

let select = (
  lastRun: React.ref<option<run>>,
  args: FeedPostSelection.args,
  data: Types.rawData,
): option<Types.data> => {
  // Disk-restored data can exist before the moderation inputs are ready.
  let? Some(moderationOpts) = args.moderationOpts
  let tuner = FeedTuner.make(args.feedTuners)
  // Tune in fetch order (stable for equal timestamps), render in data order.
  let order = data.pages->Array.mapWithIndex((_, index) => index)
  JsArray.sort(order, (left, right) => {
    let a = data.pages->Array.getUnsafe(left)
    let b = data.pages->Array.getUnsafe(right)
    a.fetchedAt - b.fetchedAt
  })->ignore
  let lastRunTuned = lastRun.current->Option.map(run => run.tuned)->Option.getOr([])
  let canReuse = ref(
    lastRun.current
    ->Option.map(run => FeedPostSelection.sameArgs(args, run.args))
    ->Option.getOr(false),
  )
  let pages = []
  for k in 0 to order->Array.length - 1 {
    let index = order->Array.getUnsafe(k)
    let page = data.pages->Array.getUnsafe(index)
    let selected = switch lastRunTuned->Array.get(k) {
    | Some(last) if canReuse.contents && last.page === page =>
      FeedTuner.tune(tuner, page.feed, false)->ignore
      last.selected
    | _ =>
      canReuse := false
      {
        Types.tuner,
        cursor: page.cursor,
        startCursor: page.startCursor,
        since: page.since,
        source: page.source,
        fetchedAt: page.fetchedAt,
        slices: FeedTuner.tune(tuner, page.feed, false)->Array.filterMap(slice =>
          FeedPostSelection.toFeedPostSlice(
            slice,
            Some(moderationOpts),
            args.ignoreFilterFor,
            args.isDiscover,
          )
        ),
      }
    }
    pages->Array.setUnsafe(index, selected)
  }
  lastRun.current = Some({
    args,
    tuned: order->Array.map(index => {
      page: data.pages->Array.getUnsafe(index),
      selected: pages->Array.getUnsafe(index),
    }),
  })
  Some({pageParams: data.pageParams, pages})
}

let itemCount = (data: option<Types.data>) => {
  let total = ref(0.)
  for page of data->Option.map(data => data.Types.pages)->Option.getOr([])->Array.asIterable {
    for slice of page.slices->Array.asIterable {
      total := total.contents + slice.items->Array.length->Int.toFloat
    }
  }
  total.contents
}
