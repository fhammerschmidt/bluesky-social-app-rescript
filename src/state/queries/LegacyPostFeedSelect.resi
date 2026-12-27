type args = {
  feedTuners: array<FeedTuner.tunerFn>,
  moderationOpts: option<ProfileModeration.options>,
  ignoreFilterFor: option<string>,
  isDiscover: bool,
}

type run = {data: LegacyPostFeedTypes.unselectedData, result: LegacyPostFeedTypes.data, args: args}

let select: (
  React.ref<option<run>>,
  args,
  LegacyPostFeedTypes.unselectedData,
) => LegacyPostFeedTypes.data

let itemCount: option<LegacyPostFeedTypes.data> => float
let assertModeration: (array<FeedApiTypes.item>, SdkModerationTypes.fullPrefs) => unit
