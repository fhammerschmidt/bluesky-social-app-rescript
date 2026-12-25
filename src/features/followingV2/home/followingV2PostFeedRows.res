// Preserve the separate Following-v2 readiness and gap policy. The shared
// row constructors do not know about the experimental anchored feed.
type input = {
  common: PostFeedRows.input,
  isAnchored: bool,
  isRetryingError: bool,
  refreshError: Nullable.t<JsError.t>,
}

type gap = [#"open" | #filled]

@module("#/features/followingV2/home/queries/postFeed")
external findGaps: array<PostFeedRows.page> => Map.t<int, gap> = "findGaps"

let plan = input => {
  let common = input.common
  // Restored pages are not yet visible if moderation has not selected them.
  let settled =
    common.isFetched &&
    !input.isRetryingError &&
    (Bindings.JsValue.isTruthy(common.data) || common.isError)
  let rows = PostFeedRows.plan(common, PostFeedRows.phase(common, settled), (rows, data, kind) => {
    if common.isVideoFeed {
      PostFeedRows.appendVideoRows(
        rows,
        PostFeedRows.pages(data),
        common.videoGridColumns,
        common.feedUriOrActorDid,
        common.blockedOrMutedAuthors,
      )
    } else {
      let gaps = input.isAnchored ? Some(findGaps(PostFeedRows.pages(data))) : None
      let prompt = input.isAnchored ? PostFeedRows.SuppressComposerPrompt : ShowComposerPrompt
      let sliceIndex = ref(-1.0)
      for entry of PostFeedRows.pages(data)->Array.entries->IteratorObject.asIterable {
        let (pageIndex, page) = entry
        for slice of PostFeedRows.slices(page) {
          sliceIndex := sliceIndex.contents + 1.0
          PostFeedRows.appendInterstitials(rows, common, kind, prompt, sliceIndex.contents)
          PostFeedRows.appendSliceRows(
            rows,
            slice,
            sliceIndex.contents,
            common.lastFetchedAt,
            common.blockedOrMutedAuthors,
            common.hasPressedShowLessUris,
          )
        }
        switch gaps->Option.flatMap(gaps => gaps->Map.get(pageIndex)) {
        | Some(gap)
          if Bindings.JsValue.isTruthy(gap) &&
          Bindings.JsValue.isTruthy(PostFeedRows.cursor(page)) =>
          // Keep the key stable as the gap fills, exactly as the TS screen did.
          rows
          ->Array.push(
            PostFeedRows.Gap({
              key: `gap-${Bindings.JsValue.toString(PostFeedRows.cursor(page))}`,
              cursor: PostFeedRows.cursor(page),
              isOpen: gap == #"open",
            }),
          )
          ->ignore
        | _ => ()
        }
      }
    }
  })
  switch input.refreshError {
  | Nullable.Value(error)
    if Bindings.JsValue.isTruthy(error) && !(common.isError && common.isEmpty) =>
    rows->Array.unshift(PostFeedRows.RefreshError({key: "refreshError", error}))
  | _ => ()
  }
  rows
}
