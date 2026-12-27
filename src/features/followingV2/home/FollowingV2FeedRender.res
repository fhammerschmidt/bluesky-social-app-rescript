@module("#/lib/strings/errors") external cleanError: JsError.t => string = "cleanError"

let renderFollowingV2 = (context: PostFeedRender.context, onFillGap, row, rowIndex) =>
  switch row {
  | PostFeedRows.RefreshError({error}) =>
    <ErrorMessage message={cleanError(error)} onPressTryAgain=context.onPressTryAgain />
  | Gap({cursor, isOpen}) =>
    <GapRow
      isOpen onFill={() => onFillGap(cursor->Nullable.getUnsafe)} hideTopBorder={rowIndex === 0.}
    />
  | row => PostFeedRender.render(FollowingV2, context, row, rowIndex)
  }
