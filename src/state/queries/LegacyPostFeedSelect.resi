type run = {
  data: LegacyPostFeedTypes.unselectedData,
  result: LegacyPostFeedTypes.data,
  args: FeedPostSelection.args,
}

let select: (
  React.ref<option<run>>,
  FeedPostSelection.args,
  LegacyPostFeedTypes.unselectedData,
) => LegacyPostFeedTypes.data

let itemCount: option<LegacyPostFeedTypes.data> => float
