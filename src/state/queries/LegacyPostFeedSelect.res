module Types = LegacyPostFeedTypes

type run = {data: Types.unselectedData, result: Types.data, args: FeedPostSelection.args}

let select = (
  lastRun: React.ref<option<run>>,
  args: FeedPostSelection.args,
  data: Types.unselectedData,
): Types.data => {
  let tuner = FeedTuner.make(args.feedTuners)
  let reusedPages = []
  switch lastRun.current {
  | Some(last) if FeedPostSelection.sameArgs(args, last.args) =>
    for index in 0 to data.pages->Array.length - 1 {
      let page = data.pages->Array.getUnsafe(index)
      switch last.data.pages->Array.get(index) {
      | Some(previous) if page === previous =>
        reusedPages->Array.push(last.result.pages->Array.getUnsafe(index))->ignore
        // Advance the new tuner across reused raw data to preserve selection.
        FeedTuner.tune(tuner, previous.feed, false)->ignore
      | _ => break
      }
    }
  | _ => ()
  }
  let pages = Array.concat(
    reusedPages,
    data.pages
    ->Array.slice(~start=reusedPages->Array.length)
    ->Array.map(page => {
      Types.api: page.api,
      tuner,
      cursor: page.cursor,
      fetchedAt: page.fetchedAt,
      slices: FeedTuner.tune(tuner, page.feed, false)->Array.filterMap(slice =>
        FeedPostSelection.toFeedPostSlice(
          slice,
          args.moderationOpts,
          args.ignoreFilterFor,
          args.isDiscover,
        )
      ),
    }),
  )
  let result: Types.data = {pageParams: data.pageParams, pages}
  lastRun.current = Some({data, result, args})
  result
}

let itemCount = (data: option<Types.data>) => {
  let total = ref(0.)
  for page of data->Option.map(data => data.pages)->Option.getOr([])->Array.asIterable {
    for slice of page.slices->Array.asIterable {
      total := total.contents + slice.items->Array.length->Int.toFloat
    }
  }
  total.contents
}
