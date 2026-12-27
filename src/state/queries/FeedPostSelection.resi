type item = FeedPostTypes.item
type t = FeedPostTypes.slice

type args = {
  feedTuners: array<FeedTuner.tunerFn>,
  moderationOpts: option<ProfileModeration.options>,
  ignoreFilterFor: option<string>,
  isDiscover: bool,
}

let toFeedPostSlice: (
  FeedSlice.t,
  option<ProfileModeration.options>,
  option<string>,
  bool,
) => option<t>

let sameArgs: (args, args) => bool
let assertModeration: (array<FeedApiTypes.item>, SdkModerationTypes.fullPrefs) => unit
